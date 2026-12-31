using GroundCompiler.Expressions;
using GroundCompiler.Statements;

namespace GroundCompiler
{
    public class Compiler_FunctionCall
    {
        FunctionCall expr;
        Compiler compiler;
        CodeEmitter emitter;

        ClassStatement? classStatement = null;
        Scope? scope = null;
        FunctionSymbol? theFunction = null;

        string? instVarName = null;
        int levelsDeep = 0;
        Variable? functionNameVariable = null;


        Variable? instVar = null;
        ArrayAccess? propertyGetArrayAccess = null;
        bool objectNodeIsPointer = false;
        Expression? objectNodeIsPointerExpression = null;

        DllFunctionSymbol? dllFunctionSymbol = null;

        public Compiler_FunctionCall(FunctionCall functionCallExpr, Compiler compiler, CodeEmitter emitter)
        {
            /*
             * De Win32 abi is veel makkelijker dan System v: bij win32 zijn er alleen 64-bits parameters en het resultaat komt in RAX.
             * In system v, een parameter kan veel groter zijn en dan wordt ie op de stack gezet. Die waarden zijn geen pointers maar de
             * concrete data zelf, dus moeten we kopieer acties gaan doen (aardig wat werk).
             * In win32 pushen we alle parameters op de stack en poppen de parameters eraf die in registers moeten komen. De rest blijft
             * op de stack. In system v kan dat niet, want parameters zijn mogelijk groter dan 64-bit.
             * Voor system v reserveren we de hele stack in 1 keer.
            */
            this.expr = functionCallExpr;
            this.compiler = compiler;
            this.emitter = emitter;

            classStatement = null;
            scope = expr.GetScope();  // normally, the scope of the functioncall is used.
            theFunction = null;

            instVarName = null;
            levelsDeep = 0;
            functionNameVariable = expr.FunctionNameNode as Variable;
        }

        public bool Handle_Constructor()
        {
            // It is NOT a function call, but a constructor! 
            if (functionNameVariable != null && Datatype.ContainsClass(functionNameVariable.Name.Lexeme))
            {
                int nrBytesToAllocate = expr.ExprType.SizeInBytes;
                emitter.ReserveOnStack(nrBytesToAllocate);
                string memPtrRegister = compiler.cpu.GetRestoredRegister(expr);
                emitter.RegisterMove("rax", memPtrRegister);
                emitter.Push();  // push the memPtr of the allocated memory

                var funcNameVar = expr.FunctionNameNode as Variable;
                var symbol = compiler.GetSymbol(funcNameVar!.Name.Lexeme, scope!, funcNameVar!.Name);
                var theClassSymbol = symbol as ClassSymbol;

                int nrFunctionArg = expr.ArgumentNodes.Count;
                int nrClassInstVars = theClassSymbol!.ClassStatement.InstanceVariableNodes.Count;
                for (int argNr = 0; argNr < nrClassInstVars; argNr++)
                {
                    Expression argExpr = expr.ArgumentNodes[argNr];
                    compiler.EmitExpression(argExpr);
                    var instVarStmt = theClassSymbol!.ClassStatement.InstanceVariableNodes[argNr];
                    compiler.EmitConversionCompatibleType(argExpr, instVarStmt.ResultType);
                    emitter.StoreInstanceVar($"{instVarStmt.Name.Lexeme}@{theClassSymbol!.ClassStatement.Name.Lexeme}", memPtrRegister, argExpr.ExprType);
                }
                emitter.Pop();  // pop the indexspacenr of the allocated memory
                compiler.cpu.FreeRegister(memPtrRegister);
                return true;
            }
            return false;
        }

        public bool Handle_Hardcoded()
        {
            if (functionNameVariable != null)
            {
                theFunction = scope!.GetFunctionAnywhere(functionNameVariable.Name.Lexeme);
                if (theFunction == null)
                    Compiler.Error($"VisitorFunctionCallExpr: {functionNameVariable!.Name.Lexeme} not found!");

                if (theFunction!.FunctionStmt.BodyNode == null)
                    return true;    // we are not calling an empty body function.

                string name = functionNameVariable.Name.Lexeme;
                var needleScope = scope;
                IScopeStatement? ownerScope = needleScope.Owner;
                while (!needleScope.Contains(name))
                {
                    if (!(ownerScope is ClassStatement || ownerScope is GroupStatement || ownerScope is ProgramNode))   // Dit zijn niet echte calling scopes.
                        levelsDeep++;

                    needleScope = needleScope.Parent;
                    if (needleScope == null)
                        break;

                    ownerScope = needleScope.Owner;
                }

                if (functionNameVariable.Name.Lexeme == "assert")
                    if (expr.ArgumentNodes.Count < 2)
                        expr.ArgumentNodes.Add(new Literal(functionNameVariable.Name.LineNumber()));

                if (functionNameVariable.Name.Lexeme == "GC_CreateThread")
                {
                    string threadName = ((Variable)expr.ArgumentNodes[0]).Name.Lexeme;

                    // Total exception to the rule: Creating a Thread.
                    emitter.CodeIR("sub",  "rsp", "0x30");
                    emitter.CodeIR("mov",  "rcx", "0");
                    emitter.CodeIR("mov",  "rdx", "0x10000");
                    emitter.CodeIR("lea",  "r8", $"[_f_Generated_{threadName}_Startup]");
                    emitter.CodeIR("mov",  "r9", "0");
                    emitter.CodeIR("mov",  "qword [rsp+0x20]", "0");
                    emitter.CodeIR("mov",  "qword [rsp+0x28]", "0");
                    emitter.CodeIR("call", $"[{emitter.DllFunctionLabel("kernel32", "CreateThread")}]");
                    emitter.CodeIR("add",  "rsp", "0x30");
                    emitter.CodeIR("jmp", $"_f_Generated_{threadName}_AfterStartup");
                    emitter.Writeline($"_f_Generated_{threadName}_Startup:");
                    emitter.CodeIR("push", "rbp");
                    emitter.CodeIR("mov",  "rax", "[main_rbp]");
                    emitter.CodeIR("mov",  "rbp", "rax");
                    emitter.CodeIR("push", "rax");
                    emitter.CodeIR("push", "qword 0");
                    emitter.CodeIR("call", $"_f_{threadName}");
                    emitter.CodeIR("mov",  "rcx", "0");
                    emitter.CodeIR("mov",  "rdx", "0");
                    emitter.CodeIR("sub",  "rsp", "0x20");
                    emitter.CodeIR("call", $"[{emitter.DllFunctionLabel("kernel32", "ExitThread")}]");
                    emitter.CodeIR("add",  "rsp", "0x20");
                    emitter.Writeline($"_f_Generated_{threadName}_AfterStartup:");
                    return true;
                }

                if (functionNameVariable.Name.Lexeme == "GC_Fork")
                {
                    string threadName = ((Variable)expr.ArgumentNodes[0]).Name.Lexeme;
                    emitter.CodeIR("mov",  "rax", "57 ;SYS_FORK");
                    emitter.CodeIR("syscall");
                    emitter.CodeIR("cmp",  "rax", "0");
                    emitter.CodeIR("jne",  $"_f_Fork_Generated_{threadName}_After");
                    emitter.CodeIR("push", "rbp");
                    emitter.CodeIR("mov",  "rax", "[main_rbp]");
                    emitter.CodeIR("mov",  "rbp", "rax");
                    emitter.CodeIR("push", "rax");
                    emitter.CodeIR("push", "qword 0");
                    emitter.CodeIR("call", $"_f_{threadName}");
                    emitter.CodeIR("mov",  "rax", "60 ;SYS_EXIT");
                    emitter.CodeIR("mov",  "rdi", "0");
                    emitter.CodeIR("syscall");
                    emitter.Writeline($"_f_Fork_Generated_{threadName}_After:");
                    return true;
                }

                if (functionNameVariable.Name.Lexeme == "GC_Clone")
                {
                    string threadName = ((Variable)expr.ArgumentNodes[0]).Name.Lexeme;
                    emitter.CodeIR("mov", "rdi", "102400 ;STACK_SIZE");
                    emitter.CodeIR("call", "malloc");
                    emitter.CodeIR("lea", "rsi", "[rax + (102400 - 128)] ;STACK_SIZE");
                    emitter.CodeIR("mov", "rax", "56 ;SYS_CLONE");
                    emitter.CodeIR("xor", "r8", "r8 ;no Thread Local Storage");
                    emitter.CodeIR("lea", "rdx", "[rsi + 16]");  // we geven wat ruimte in het gereserveerde geheugen
                    emitter.CodeIR("lea", "r10", "[rsi + 32]");
                    //CLONE_FLAGS equ (0x00000100 + 0x00000200 + 0x00000400 + 0x00000800 + 0x00010000)
                    //                ; CLONE_VM   | CLONE_FS   | CLONE_FILES  | CLONE_SIGHAND  | CLONE_THREAD
                    emitter.CodeIR("mov", "rdi", "0x00000100 + 0x00000200 + 0x00000400 + 0x00000800 + 0x00010000");
                    emitter.CodeIR("syscall");
                    emitter.CodeIR("cmp", "rax", "0");
                    emitter.CodeIR("jne", $"_f_Clone_Generated_{threadName}_After");
                    emitter.CodeIR("push", "rbp");
                    emitter.CodeIR("mov", "rax", "[main_rbp]");
                    emitter.CodeIR("mov", "rbp", "rax");
                    emitter.CodeIR("push", "rax");
                    emitter.CodeIR("push", "qword 0");
                    emitter.CodeIR("call", $"_f_{threadName}");
                    emitter.CodeIR("mov", "rax", "60 ;SYS_EXIT");
                    emitter.CodeIR("mov", "rdi", "0");
                    emitter.CodeIR("syscall");
                    emitter.Writeline($"_f_Clone_Generated_{threadName}_After:");
                    return true;
                }

                if (functionNameVariable.Name.Lexeme == "zero")
                {
                    var arg = expr.ArgumentNodes[0];
                    if (arg is Variable theZeroVar)
                    {
                        long sizeToClean = 0;
                        if (expr.ArgumentNodes.Count == 1)
                            sizeToClean = theZeroVar.ExprType.SizeInBytes;
                        else if (expr.ArgumentNodes.Count == 2)
                        {
                            var theLiteral = expr.ArgumentNodes[1] as Literal;
                            if (theLiteral != null && theLiteral.ExprType.Contains(Datatype.TypeEnum.Integer))
                                sizeToClean = (long)theLiteral!.Value!;
                            else
                                Compiler.Error("Invalid Literal in zero function.");
                        }
                        else
                            Compiler.Error("Invalid number of arguments in zero function. Only 1 or 2 allowed.");

                        compiler.EmitExpression(arg);

                        emitter.CodeIR("push", "rcx");  // rcx = nr of bytes
                        emitter.CodeIR("push", "rdi");  // rdi = destination pointer
                        emitter.CodeIR("mov", "rdi", "rax");
                        emitter.CodeIR("mov", "rcx", $"{sizeToClean}");
                        emitter.CodeIR("xor", "eax", "eax");
                        emitter.CodeIR("cld");
                        emitter.CodeIR("rep", "stosb");
                        emitter.CodeIR("pop", "rdi");
                        emitter.CodeIR("pop", "rcx");
                        return true;
                    }
                }
            }
            return false;
        }

        public bool Handle_MethodCall()
        {
            instVar = null;
            propertyGetArrayAccess = null;
            objectNodeIsPointer = false;
            objectNodeIsPointerExpression = null;

            // When we have an methodcall, we use the scope from the class
            if (expr.FunctionNameNode is PropertyExpression propertyGet)
            {
                if (propertyGet.ObjectNode is Variable functionNameVar)
                {
                    instVar = functionNameVar;
                    string funcName = functionNameVar.Name.Lexeme;
                    var theSymbol = scope!.GetVariableAnywhere(funcName);

                    if (theSymbol is ParentScopeVariable parentSymbol)
                        levelsDeep = parentSymbol.LevelsDeep;

                    var theClass = theSymbol!.GetClassStatement();
                    if (theClass != null)
                    {
                        scope = theClass.GetScope();
                        if (theSymbol != null)
                            instVarName = theSymbol.Name;
                    }

                    var theGroupStmt = theSymbol!.GetGroupStatement();
                    if (theGroupStmt != null)
                        scope = theGroupStmt.GetScope();
                }

                if (propertyGet.ObjectNode is ThisExpression objectNodeThis)
                {
                    instVarName = "this";
                    if (expr.FindParentType(typeof(ClassStatement)) is ClassStatement cStmt)
                        classStatement = cStmt;
                }

                objectNodeIsPointer = Datatype.IsPointerType(propertyGet.ObjectNode.ExprType);
                if (objectNodeIsPointer)
                {
                    objectNodeIsPointerExpression = propertyGet.ObjectNode;
                    classStatement = propertyGet.ObjectNode.ExprType.Base.Properties["classStatement"] as ClassStatement;
                    if (classStatement != null)
                        scope = classStatement.GetScope();
                }

                if (propertyGet.ObjectNode is ArrayAccess objectNodeArray)
                {
                    propertyGetArrayAccess = objectNodeArray;

                    classStatement = propertyGet.ObjectNode.ExprType.Properties["classStatement"] as ClassStatement;
                    if (classStatement != null)
                        scope = classStatement.GetScope();
                }
                string functionName = propertyGet.Name.Lexeme;
                theFunction = compiler.GetSymbol(functionName, scope!, propertyGet.Name) as FunctionSymbol;
            }
            return false;
        }

        public bool Handle_InternalCall()
        {
            dllFunctionSymbol = theFunction as DllFunctionSymbol;
            if (dllFunctionSymbol != null)
            {
                // A mismatch between the number of arguments and the number of declared parameters
                // would make the register/stack allocation of the ABI code generation inconsistent
                // (more pops than pushes, parameters read from the wrong places, ...).
                if (dllFunctionSymbol.FunctionStmt.Parameters.Count != expr.ArgumentNodes.Count)
                    Compiler.Error($"dll function {dllFunctionSymbol.FunctionStmt.Name.Lexeme} is declared with {dllFunctionSymbol.FunctionStmt.Parameters.Count} parameters, but the call passes {expr.ArgumentNodes.Count} arguments.");
                return false;
            }

            int nrArguments = expr.ArgumentNodes.Count + 2;  // +2 for lexicalparentframe and "this", which is added the last. Only needed for local calls.
            int nrArgumentsToRelease = nrArguments;
            if (nrArguments % 2 == 1)
            {
                emitter.Push8BytesForStackAlignment();  // this one will be automatically popped, because the ret statement will be 16 bytes wide.
                nrArgumentsToRelease += 1;
            }

            bool stackAlignmentDone = false;
            if ((!emitter.IsAlign16(emitter.StackPos) && (nrArguments % 2 == 0)) || (emitter.IsAlign16(emitter.StackPos) && (nrArguments % 2 == 1)))
            {
                stackAlignmentDone = true;  // this one will NOT be automatically popped, so we do it ourselves after calling the function.
                emitter.Push8BytesForStackAlignment();
            }

            /* Het idee is om alle parameters op de stack te zetten en vervolgens de parameters 
               die in registers geladen moeten worden weer van de stack af te halen. De stack moet wel 16-byte aligned worden. */

            // We iterate the parameters and put them on the stack.
            List<FunctionParameter> fPars = theFunction!.FunctionStmt.Parameters;
            for (int i = (nrArguments - 3); i >= 0; i--)
            {
                var arg = expr.ArgumentNodes[i];
                compiler.EmitExpression(arg);

                FunctionParameter fPar = fPars[i];
                compiler.EmitConversionCompatibleType(arg, fPar.TheType);

                emitter.Push(arg.ExprType);
            }


            if (instVarName == "this")
                emitter.CodeIR("mov", "rax", "[rbp+G_PARAMETER_LEXPARENT]");    // "this" is the same lexical level, so as a trick we use the previous lexparent as lexparent.
            else
            {
                if (instVarName != null || propertyGetArrayAccess != null || objectNodeIsPointer == true)
                    emitter.CodeIR("mov", "rax", "[main_rbp]");
                else
                {
                    if (levelsDeep == 0)
                    {
                        if (instVarName != null || propertyGetArrayAccess != null)
                            emitter.CodeIR("mov", "rax", "[main_rbp]");
                        else
                            emitter.CodeIR("mov", "rax", "rbp");         // normal parent frame for normal functions
                    }
                    else
                    {
                        int loopNr = levelsDeep - 1;
                        emitter.CodeIR("mov", "rax", "[rbp+G_PARAMETER_LEXPARENT]");    // parameter 2, lexical parent
                        for (int i = 0; i < loopNr; i++)
                            emitter.CodeIR("mov", "rax", "[rax]");
                    }
                }
            }
            emitter.Push();


            // Add "this" or null if there is no class instance. Position: [rbp+16] // first parameter
            if (instVarName == "this")
            {
                var functionStmt = expr.FindParentType(typeof(FunctionStatement)) as FunctionStatement;
                string procName = functionStmt!.Name.Lexeme;
                string theName = emitter.AssemblyVariableNameForFunctionParameter(procName, "this", classStatement?.Name.Lexeme);
                emitter.LoadFunctionParameter64(theName);
            }
            else if (instVarName != null && instVarName != "this" && instVar != null)
                compiler.VariableRead(instVar);
            else if (propertyGetArrayAccess != null)
                compiler.ArrayAccess(propertyGetArrayAccess, addressOf: true);
            else if (objectNodeIsPointer)
                compiler.EmitExpression(objectNodeIsPointerExpression);
            else
                emitter.LoadNull();

            emitter.Push();

            emitter.CallFunction(theFunction, expr);

            emitter.StackPop(8*nrArgumentsToRelease);  // The popping is automatically done with the RET statement. StackPop is only for our bookkeeping.
            if (stackAlignmentDone)
                emitter.Pop8BytesForStackAlignment();  // Really pop the extra alignment 8 bytes.

            return true;
        }


        public bool Windows_X64_ABI()
        {
            if ((dllFunctionSymbol == null) || (compiler.session.CompileForLinux))
                return false;

            string functionName = (string)dllFunctionSymbol.FunctionStmt.Name.Lexeme;

            int nrArguments = expr.ArgumentNodes.Count;

            /* When the result is a struct bigger than 8 bytes, the caller reserves space for the
               result and passes a pointer to it in RCX (the hidden result pointer). That pointer
               takes the first register slot, so only 3 arguments fit in the registers (rdx, r8, r9).
               Without a hidden result pointer the first 4 arguments go in rcx, rdx, r8 and r9. */
            bool hiddenResultPointer = false;
            if (dllFunctionSymbol.FunctionStmt.ResultDatatype?.isClass() ?? false)
                hiddenResultPointer = dllFunctionSymbol.FunctionStmt.ResultDatatype.SizeInBytes > 8;

            int registerArguments = hiddenResultPointer ? 3 : 4;
            int nrArgumentsToRelease = nrArguments - registerArguments;   // the first ones are put in the registers

            if ((nrArgumentsToRelease > 0) && (nrArgumentsToRelease % 2 == 1))
            {
                emitter.Push8BytesForStackAlignment();
                nrArgumentsToRelease += 1;
            }

            // We iterate the parameters and put them on the stack.
            List<FunctionParameter> fPars = theFunction!.FunctionStmt.Parameters;
            for (int i = (nrArguments - 1); i >= 0; i--)
            {
                var arg = expr.ArgumentNodes[i];
                compiler.EmitExpression(arg);

                FunctionParameter fPar = fPars[i];
                compiler.EmitConversionCompatibleType(arg, fPar.TheType);
                EmitCompressedParameters(arg, scope);

                emitter.Push(arg.ExprType);
            }

            int registerIndex = 0;

            /* When the returntype is bigger than 8 bytes, we need to reserve space on the stack and put it in RCX */
            if (hiddenResultPointer)
            {
                int nrBytes = dllFunctionSymbol.FunctionStmt.ResultDatatype!.SizeInBytes;
                emitter.ReserveOnStack(nrBytes, "rcx");
                registerIndex += 1;
            }

            string groupName = (string)dllFunctionSymbol.FunctionStmt.Properties["group"];
            //string functionName = (string)dllFunctionSymbol.FunctionStmt.Name.Lexeme;

            int resultRAXsize = dllFunctionSymbol.FunctionStmt.Result_RAX_Register_Size();

            /* Put the arguments that fit in registers into their register. The remaining arguments
               stay on the stack (they were pushed above, in reverse order). With a hidden result
               pointer only 3 arguments fit in the registers, so the 4th and further arguments
               stay on the stack as well. */
            for (int i = 0; i < nrArguments && i < registerArguments; i++)
                InsertFastCallArgument(registerIndex++, expr.ArgumentNodes[i]);

            int stackToReserve = 32;
            if (!emitter.IsAlign16(emitter.StackPos - stackToReserve))
                stackToReserve += 8;    // align the stack to 16 bytes
            string hexStackToReserve = stackToReserve.ToString("X");
            emitter.CodeIR("sub", "rsp", $"{hexStackToReserve}h");
            emitter.StackSub(stackToReserve);
            emitter.CodeIR("call", $"[{emitter.DllFunctionLabel(groupName, functionName)}]");
            emitter.CodeIR("add", "rsp", $"{hexStackToReserve}h");
            emitter.StackAdd(stackToReserve);
            // If we have more parameters than fit in the registers, than we need to free those stack parameters.
            if (nrArgumentsToRelease > 0)
            {
                int extraToRelease = ((nrArgumentsToRelease * 8) + 15) & ~15;
                emitter.CodeIR("add", "rsp", $"{extraToRelease}");
                emitter.StackPop(extraToRelease);
            }

            ZeroOut_Normal_RAX_result(resultRAXsize);

            // Check for compressed result
            if (dllFunctionSymbol.FunctionStmt.ResultDatatype?.isClass() ?? false)
            {
                var classStatement = dllFunctionSymbol.FunctionStmt.ResultDatatype.Properties["classStatement"] as ClassStatement;
                if (classStatement != null && classStatement.CanBeCompressedToRegister_win64())
                    this.expr.Properties["CompressedResultWin64"] = classStatement.SizeInBytes();
            }

            return true;
        }

        public bool SystemV_AMD64_ABI()
        {
            if ((!compiler.session.CompileForLinux) || (dllFunctionSymbol == null))
                return false;

            int nrArguments = expr.ArgumentNodes.Count;
            LinuxAbiParameterManager? lpm = new LinuxAbiParameterManager(compiler.cpu, emitter, dllFunctionSymbol!);
            lpm.Load(expr.ArgumentNodes, theFunction!.FunctionStmt.Parameters);    // The difficult Linux System V AMD64 Abi

            /* Stack parameters are not pushed on the machine stack: they are copied in one
             * reserved area (see ReserveOnRSP below), where r10 points to. Only parameters
             * that go in a register are pushed, and they are popped again before the call.
             * So after the call only the reserved area and the alignment padding must be freed. */

            bool stackAlignmentNeeded = false;
            if (!emitter.IsAlign16(emitter.StackPos))
            {
                stackAlignmentNeeded = true;
                emitter.Push8BytesForStackAlignment();
            }

            string? reserveTmpRegister = null;
            if (lpm!.totalStackByteSize > 0)
            {
                reserveTmpRegister = emitter.cpu.GetTmpRegister();
                emitter.cpu.FreeRegister(reserveTmpRegister);
                emitter.ReserveOnRSP(lpm.totalStackByteSize, reserveTmpRegister);
            }


            List<FunctionParameter> fPars = theFunction!.FunctionStmt.Parameters;
            for (int i = (nrArguments - 1); i >= 0; i--)
            {
                var arg = expr.ArgumentNodes[i];
                compiler.EmitExpression(arg);

                FunctionParameter fPar = fPars[i];
                compiler.EmitConversionCompatibleType(arg, fPar.TheType);

                if (fPar.Properties.ContainsKey(FunctionParameterPropKey.LinuxOneRegisterParameter))
                {
                    PushLinuxOneRegisterParameter(arg, fPar.TheType.SizeInBytes);
                    continue;
                }

                if (fPar.Properties.ContainsKey(FunctionParameterPropKey.LinuxTwoRegisterParameter))
                {
                    PushLinuxTwoRegisterParameter(arg, fPar.TheType.SizeInBytes);
                    continue;
                }

                if (fPar.Properties.ContainsKey(FunctionParameterPropKey.LinuxLargeParameterOnStack))
                {
                    // r10 holds the start of the reserved stack area (see ReserveOnRSP).
                    // Copy the parameter to the stack area. The value is in the memory rax points to.
                    int startOffset = (int)fPar.Properties[FunctionParameterPropKey.LinuxParameterStackOffset]!;
                    int nrBytes = (int)fPar.Properties[FunctionParameterPropKey.LinuxParameterNrBytes]!;
                    string tmpReg = compiler.cpu.GetTmpRegister();
                    int offsetInParam = 0;

                    int nrFullQwords = nrBytes / 8;
                    for (int j = 0; j < nrFullQwords; j++)
                    {
                        emitter.CodeIR("mov", tmpReg, $"[rax+0x{(j * 8).ToString("x")}]");
                        emitter.CodeIR("mov", $"[r10+0x{(startOffset + j * 8).ToString("x")}]", tmpReg);
                        offsetInParam += 8;
                    }

                    // The size of the struct is not necessarily a multiple of 8 (e.g. 20 bytes):
                    // copy the remaining bytes as well, otherwise the tail of the struct stays garbage.
                    int remaining = nrBytes - offsetInParam;
                    if (remaining >= 4)
                    {
                        emitter.CodeIR("mov", $"{tmpReg}d", $"[rax+0x{offsetInParam.ToString("x")}]");
                        emitter.CodeIR("mov", $"[r10+0x{(startOffset + offsetInParam).ToString("x")}]", $"{tmpReg}d");
                        offsetInParam += 4;
                        remaining -= 4;
                    }
                    if (remaining >= 2)
                    {
                        emitter.CodeIR("mov", $"{tmpReg}w", $"[rax+0x{offsetInParam.ToString("x")}]");
                        emitter.CodeIR("mov", $"[r10+0x{(startOffset + offsetInParam).ToString("x")}]", $"{tmpReg}w");
                        offsetInParam += 2;
                        remaining -= 2;
                    }
                    if (remaining >= 1)
                    {
                        emitter.CodeIR("mov", $"{tmpReg}b", $"[rax+0x{offsetInParam.ToString("x")}]");
                        emitter.CodeIR("mov", $"[r10+0x{(startOffset + offsetInParam).ToString("x")}]", $"{tmpReg}b");
                    }

                    compiler.cpu.FreeRegister(tmpReg);
                    continue;
                }

                if (fPar.Properties.ContainsKey(FunctionParameterPropKey.LinuxNormalParameterOnStack))
                {
                    // A scalar parameter that didn't fit in a register. The value is in rax (integer)
                    // or in xmm0 (float); it is NOT in the memory rax points to.
                    int startOffset = (int)fPar.Properties[FunctionParameterPropKey.LinuxParameterStackOffset]!;
                    if (fPar.TheType.Contains(Datatype.TypeEnum.FloatingPoint))
                        emitter.CodeIR("movq", $"qword [r10+0x{startOffset.ToString("x")}]", "xmm0");
                    else
                        emitter.CodeIR("mov", $"qword [r10+0x{startOffset.ToString("x")}]", "rax");
                    continue;
                }

                emitter.Push(arg.ExprType);
            }
            
            nrArguments = expr.ArgumentNodes.Count;

            string groupName = (string)dllFunctionSymbol.FunctionStmt.Properties["group"];
            string functionName = (string)dllFunctionSymbol.FunctionStmt.Name.Lexeme;

            foreach (string reg in lpm.registerAllocation)
            {
                compiler.cpu.ReserveRegister(reg);
                if (reg.StartsWith("xmm"))
                    emitter.PopFloat(reg);
                else
                    emitter.Pop(null, reg);
                compiler.cpu.FreeRegister(reg);
            }

            emitter.CodeIR("call", emitter.DllFunctionLabel(groupName, functionName));
            if (stackAlignmentNeeded)
                emitter.Pop8BytesForStackAlignment();

            // Free the reserved stack area that held the stack parameters. The register
            // parameters were already popped before the call, so there is nothing else to free.
            if (lpm.totalStackByteSize > 0)
                emitter.FreeOnRSP(lpm.totalStackByteSize, reserveTmpRegister);

            int resultRAXsize = dllFunctionSymbol.FunctionStmt.Result_RAX_Register_Size();
            ZeroOut_Normal_RAX_result(resultRAXsize);

            // Check for compressed result. MEMORY class results (and results > 16 bytes) are
            // returned via the hidden pointer in rax, so they need no compressed-result handling.
            if (dllFunctionSymbol.FunctionStmt.ResultDatatype?.isClass() ?? false)
            {
                var classStatement = dllFunctionSymbol.FunctionStmt.ResultDatatype.Properties["classStatement"] as ClassStatement;
                if (classStatement != null && classStatement.CanBeCompressedToRegister_linux64())
                {
                    this.expr.Properties["StructResultLinuxType"] = classStatement.LinuxResultLayout();
                    this.expr.Properties["StructResultLinuxSize"] = classStatement.SizeInBytes();
                }
            }
            return true;
        }


        public void ZeroOut_Normal_RAX_result(int resultRAXsize = 0)
        {
            /* Clear the necessary bits in the rax result when the result is a C int or boolean. */
            if (resultRAXsize == -4)
                emitter.CodeIR("movsxd", "rax", "eax");
            else if (resultRAXsize == 4)
                emitter.CodeIR("mov", "eax", "eax");  // a simple mov does zero fill.
            else if (resultRAXsize == -2)
                emitter.CodeIR("movsxd", "rax", "ax");
            else if (resultRAXsize == 2)
                emitter.CodeIR("movzx", "rax", "ax");
            else if (resultRAXsize == 1)
                emitter.CodeIR("movzx", "rax", "al");
        }


        public void InsertFastCallArgument(int index, Expression expr)
        {
            string theRegister = "rax";

            if (expr.ExprType.Contains(Datatype.TypeEnum.FloatingPoint))
            {
                switch (index)
                {
                    case 0:
                        theRegister = "xmm0";
                        break;
                    case 1:
                        theRegister = "xmm1";
                        break;
                    case 2:
                        theRegister = "xmm2";
                        break;
                    case 3:
                        theRegister = "xmm3";
                        break;
                    default:
                        Compiler.Error($"InsertFastCallArgument: the {index + 1}:th argument does not fit in the register arguments (xmm0-xmm3). It should have stayed on the stack.");
                        break;
                }
                compiler.cpu.ReserveRegister(theRegister);
                emitter.Pop(expr, theRegister);
                compiler.cpu.FreeRegister(theRegister);
            }
            else
            {
                switch (index)
                {
                    case 0:
                        theRegister = "rcx";
                        break;
                    case 1:
                        theRegister = "rdx";
                        break;
                    case 2:
                        theRegister = "r8";
                        break;
                    case 3:
                        theRegister = "r9";
                        break;
                    default:
                        Compiler.Error($"InsertFastCallArgument: the {index + 1}:th argument does not fit in the register arguments (rcx, rdx, r8, r9). It should have stayed on the stack.");
                        break;
                }
                compiler.cpu.ReserveRegister(theRegister);
                emitter.Pop(expr, theRegister);
                compiler.cpu.FreeRegister(theRegister);
            }
        }

        // The X64 ABI doesn't want a pointer if the struct can be compressed to an 8 byte value.
        public void EmitCompressedParameters(Expression? arg, Scope? scope)
        {
            if (arg != null && !arg.ExprType.Contains(Datatype.TypeEnum.CustomClass))
                return;

            if (arg is ArrayAccess or FunctionCall)
                return;

            if (arg is Variable or PropertyExpression)
            {
                var classStatement = arg.ExprType.Properties["classStatement"] as ClassStatement;
                if (classStatement != null && classStatement.CanBeCompressedToRegister_win64())
                    emitter.Unindirect(classStatement.SizeInBytes());   // mov rax, [rax]
            }
            else
                Compiler.Error("not an arg? in EmitCompressedParameters");
        }


        public void PushLinuxOneRegisterParameter(Expression? arg, int sizeInBytes)
        {
            /* The parameter is a struct of 8 bytes or less that goes in one register.
             * This method must always push exactly one 8-byte value, because the caller
             * pops one value per allocated register. */
            if (arg == null)
                return;

            if (arg is Variable or PropertyExpression)
                emitter.Unindirect(sizeInBytes);   // mov rax, [rax]: rax holds a pointer to the data
            else if (arg is ArrayAccess)
            {
                // rax already holds the element value (elements are 8 bytes or less).
            }
            else if (arg is FunctionCall)
            {
                // A function call result is in rax (INTEGER class) or in xmm0 (SSE class of 8 bytes or less).
                var classStatement = arg.ExprType.Properties["classStatement"] as ClassStatement;
                if (classStatement != null && sizeInBytes <= 8 &&
                    classStatement.GetLinuxStructClass() == ClassStatement.LinuxStructClass.SSE)
                    emitter.CodeIR("movq", "rax", "xmm0");
            }
            else if (Datatype.IsPointerType(arg.ExprType))
                emitter.Unindirect(sizeInBytes);   // a pointer argument that points to the struct data
            else
                Compiler.Error("not an arg? in PushLinuxOneRegisterParameter");

            emitter.Push();
        }


        public void PushLinuxTwoRegisterParameter(Expression? arg, int sizeInBytes)
        {
            /* The parameter is a struct of 9-16 bytes that goes in two registers of the same class.
             * This method must always push exactly two 8-byte values (highest eightbyte first,
             * so the first eightbyte ends up on top of the stack). */
            if (arg == null)
                return;

            if ((arg is Variable or PropertyExpression) || Datatype.IsPointerType(arg.ExprType))
            {
                compiler.cpu.ReserveRegister("r11");
                emitter.CodeIR("mov", "r11", "rax");
                emitter.Unindirect(sizeInBytes - 8, "[rax+8]");
                emitter.Push();
                emitter.CodeIR("mov", "rax", "r11");
                emitter.Unindirect(8);
                emitter.Push();
                compiler.cpu.FreeRegister("r11");
            }
            else
                Compiler.Error("not an arg? in PushLinuxTwoRegisterParameter");
        }
    }
}
