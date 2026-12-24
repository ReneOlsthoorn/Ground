using GroundCompiler.Expressions;
using GroundCompiler.Statements;

namespace GroundCompiler
{
    public partial class Compiler : Statement.IVisitor<object?>, Expression.IVisitor<object?>
    {
        public Symbol? GetSymbol(string name, Scope scope, Token? symbolToken = null)
        {
            var symbol = scope.GetVariable(name);
            if (symbol == null)
            {
                symbol = scope.GetVariableAnywhere(name);
                if (symbol == null)
                    Compiler.Error($"Symbol \"{name}\" does not exist.", symbolToken);
            }
            return symbol;
        }

        public static void Error(string message, Token? token = null)
        {
            Console.ForegroundColor = ConsoleColor.Red;
            Console.WriteLine("ERROR:\r\n" + message);
            if (token != null) { Console.WriteLine(token.LineLocation()); }
            Console.ResetColor();
            Environment.Exit(0);
        }

        public static void Warning(string message, Token? token = null)
        {
            Console.ForegroundColor = ConsoleColor.Yellow;
            Console.WriteLine("WARNING: " + message);
            if (token != null) { Console.WriteLine(token.LineLocation()); }
            Console.ResetColor();
        }

        public void EmitExpression(Expression expr, Datatype targetType)
        {
            if (expr is Literal exprLiteral && targetType.Name == "byte")
                exprLiteral.ConvertToByteValue();

            this.EmitExpression(expr);
        }

        public void EmitFunctions(List<FunctionStatement> usedFunctions)
        {
            foreach (var funcStatement in usedFunctions)
            {
                if (funcStatement.BodyNode == null)
                    continue;

                var emittedProcedure = new EmittedProcedure(functionStatement: funcStatement, classStatement: null, emitter);
                emittedProcedure.MainCallback = () =>
                {
                    TraceEnter(funcStatement.BodyNode);
                    VisitorBlock(funcStatement.BodyNode);
                    TraceExit(funcStatement.BodyNode);
                };
                emittedProcedure.Emit();
            }
        }

        public void EmitClasses(List<ClassSymbol> usedClasses)
        {
            foreach (var aClass in usedClasses)
            {
                var classStatement = aClass.ClassStatement;
                var emittedClass = new EmittedClass(classStatement, emitter);
                emittedClass.MethodCallback = (aMethod) =>
                {
                    TraceEnter(aMethod.BodyNode);
                    VisitorBlock(aMethod.BodyNode);
                    TraceExit(aMethod.BodyNode);
                };
                emittedClass.Emit();
            }
        }


        public void VariableRead(Variable variableExpr)
        {
            var currentScope = variableExpr.GetScope();
            var symbol = GetSymbol(variableExpr.Name.Lexeme, currentScope!, variableExpr.Name);
            string reg;

            if (symbol is LocalVariableSymbol localVarSymbol)
                emitter.LoadFunctionVariable64(emitter.AssemblyVariableName(localVarSymbol, currentScope?.Owner), localVarSymbol.DataType);
            else if (symbol is FunctionParameterSymbol funcParSymbol)
                emitter.LoadFunctionParameter64(emitter.AssemblyVariableName(funcParSymbol), funcParSymbol.DataType);
            else if (symbol is ParentScopeVariable parentSymbol)
            {
                reg = emitter.Gather_LexicalParentStackframe(parentSymbol.LevelsDeep);
                emitter.LoadParentFunctionVariable64(emitter.AssemblyVariableName(symbol.Name, parentSymbol!.TheScopeStatement), parentSymbol.DataType);
                cpu.FreeRegister(reg);
            }
            else if (symbol is FunctionSymbol funcSymbol)
                emitter.LoadFunction(emitter.ConvertToAssemblyFunctionName(funcSymbol.Name));
            else if (symbol is HardcodedVariable hardcodedSymbol)
            {
                if (symbol.Name == "GC_ScreenText")
                    emitter.LoadSystemVarsVariable("screentext1_p");

                if (symbol.Name == "GC_ScreenColors")
                    emitter.LoadSystemVarsVariable("font32_charcolor_p");

                if (symbol.Name == "GC_ScreenText_U32")
                    emitter.LoadSystemVarsVariable("screentext4_p");

                if (symbol.Name == "GC_Colortable")
                    emitter.LoadSystemVarsVariable("colortable_p");

                if (symbol.Name == "GC_ScreenFont")
                    emitter.LoadSystemVarsVariable("font256_p");

                if (symbol.Name == "GC_CurrentExeDir")
                    emitter.LoadAssemblyVariableString("currentExeDirChars");

                if (symbol.Name == "GC_Float_Infinity") {
                    emitter.LoadInfinityFloat64();
                }
            }
            else if (symbol is GroupSymbol groupSymbol)
                Compiler.Error("VariableAccessWrite >> Not implemented yet.");
        }


        public void VariableWrite(Variable variableExpr)
        {
            var currentScope = variableExpr.GetScope();
            var symbol = GetSymbol(variableExpr.Name.Lexeme, currentScope!, variableExpr.Name);
            string reg;

            if (symbol is LocalVariableSymbol localVarSymbol)
                emitter.StoreFunctionVariable64(emitter.AssemblyVariableName(localVarSymbol, currentScope?.Owner), localVarSymbol.DataType);
            else if (symbol is FunctionParameterSymbol funcParSymbol)
                emitter.StoreFunctionParameter64(emitter.AssemblyVariableName(funcParSymbol), funcParSymbol.DataType);
            else if (symbol is ParentScopeVariable parentSymbol)
            {
                reg = emitter.Gather_LexicalParentStackframe(parentSymbol.LevelsDeep);
                emitter.StoreParentFunctionParameter64(emitter.AssemblyVariableName(symbol.Name, parentSymbol!.TheScopeStatement), parentSymbol.DataType);
                cpu.FreeRegister(reg);
            }
            else if (symbol is FunctionSymbol funcSymbol)
                Compiler.Error("VariableAccessWrite >> Not implemented yet.");
            else if (symbol is HardcodedVariable hardcodedSymbol)
                Compiler.Error("VariableAccessWrite >> Not implemented yet.");
            else if (symbol is GroupSymbol groupSymbol)
                Compiler.Error("VariableAccessWrite >> Not implemented yet.");
        }


        public void VariableAssignment(Variable variableExpr, Assignment assignment)
        {
            var currentScope = variableExpr.GetScope();
            var symbol = GetSymbol(variableExpr.Name.Lexeme, currentScope!, variableExpr.Name);
            string reg;

            if (symbol is LocalVariableSymbol localVarSymbol)
            {
                EmitExpression(assignment.RightOfEqualSignNode);
                EmitConversionCompatibleType(assignment.RightOfEqualSignNode, assignment.LeftOfEqualSignNode.ExprType);
                emitter.StoreFunctionVariable64(emitter.AssemblyVariableName(localVarSymbol, currentScope?.Owner), localVarSymbol.DataType);
            }
            else if (symbol is FunctionParameterSymbol funcParSymbol)
            {
                EmitExpression(assignment.RightOfEqualSignNode);
                EmitConversionCompatibleType(assignment.RightOfEqualSignNode, assignment.LeftOfEqualSignNode.ExprType);
                emitter.StoreFunctionParameter64(emitter.AssemblyVariableName(funcParSymbol), funcParSymbol.DataType);
            }
            else if (symbol is ParentScopeVariable parentSymbol)
            {
                var assemblyVarName = emitter.AssemblyVariableName(symbol.Name, parentSymbol!.TheScopeStatement);
                if (parentSymbol.DataType.IsReferenceType)
                {
                    reg = emitter.Gather_LexicalParentStackframe(parentSymbol.LevelsDeep);
                    emitter.LoadParentFunctionVariable64(assemblyVarName, parentSymbol.DataType);
                    cpu.FreeRegister(reg);
                }
                EmitExpression(assignment.RightOfEqualSignNode);
                EmitConversionCompatibleType(assignment.RightOfEqualSignNode, assignment.LeftOfEqualSignNode.ExprType);
                reg = emitter.Gather_LexicalParentStackframe(parentSymbol.LevelsDeep);
                emitter.StoreParentFunctionParameter64(assemblyVarName, parentSymbol.DataType);
                cpu.FreeRegister(reg);
            }
            else if (symbol is FunctionSymbol funcSymbol)
                Compiler.Error("Not implemented yet. See VariableAccessAssignment.");
            else if (symbol is HardcodedVariable hardcodedSymbol)
                EmitExpression(assignment.RightOfEqualSignNode);
            else if (symbol is GroupSymbol groupSymbol)
                Compiler.Error("Not implemented yet. See VariableAccessAssignment.");
        }


        public void PropertyExpressionsAddressOf(PropertyExpression expr)
        {
            // The deepest PropertyExpression is the first we need to evaluate. I use a stack to do that.
            Stack<PropertyExpression> propExprStack = new();
            propExprStack.Push(expr);
            PropertyExpression needle = expr;
            while (needle.ObjectNode is PropertyExpression propExpr)
            {
                needle = propExpr;
                propExprStack.Push(propExpr);
            }
            while (propExprStack.Count > 0)
            {
                needle = propExprStack.Pop();
                PropertyExpressionAddressOf(needle);
            }
        }


        public void PropertyExpressionAddressOf(PropertyExpression expr)
        {
            bool objectNodeIsPointer = Datatype.IsPointerType(expr.ObjectNode.ExprType);

            ClassStatement classStatement = null;
            if (objectNodeIsPointer)
                classStatement = expr.ObjectNode.ExprType.Base.Properties["classStatement"] as ClassStatement;
            else
                classStatement = expr.ObjectNode.ExprType.Properties["classStatement"] as ClassStatement;

            var instVar = classStatement!.InstanceVariableNodes.First((instVariable) => instVariable.Name.Lexeme == expr.Name.Lexeme);

            var functionStmt = expr.FindParentType(typeof(FunctionStatement)) as FunctionStatement;
            string procName = functionStmt!.Name.Lexeme;

            if (expr.ObjectNode is ThisExpression thisExpression)
            {
                string theName = emitter.AssemblyVariableNameForFunctionParameter(procName, "this", classStatement.Name.Lexeme);
                emitter.LoadFunctionParameter64(theName);
            } else if (expr.ObjectNode is Variable objVar)
            {
                VariableRead(objVar);
            } else if (expr.ObjectNode is ArrayAccess arrayVar)
            {
                ArrayAccess(arrayVar, addressOf: false);
            } else if (objectNodeIsPointer)
            {
                EmitExpression(expr.ObjectNode);
            }
            else if (expr.ObjectNode is FunctionCall or Grouping)
            {
                EmitExpression(expr.ObjectNode);
            }

            string instVarReg = cpu.GetTmpRegister();
            emitter.CodeIR("mov", $"{instVarReg}", "rax");
            emitter.LeaInstanceVar($"{instVar.Name.Lexeme}@{classStatement.Name.Lexeme}", instVarReg, instVar.ResultType);
            cpu.FreeRegister(instVarReg);
        }


        public void VariableAddressOf(Variable variableExpr)
        {
            // A reference type must always return the memory location, and never the Lea of the variable.
            if (variableExpr.ExprType.IsReferenceType)
            {
                VariableRead(variableExpr);
                return;
            }

            var currentScope = variableExpr.GetScope();
            var symbol = GetSymbol(variableExpr.Name.Lexeme, currentScope!, variableExpr.Name);
            string reg;

            if (symbol is LocalVariableSymbol localVarSymbol)
                emitter.LeaFunctionVariable64(emitter.AssemblyVariableName(localVarSymbol, currentScope?.Owner));
            else if (symbol is FunctionParameterSymbol funcParSymbol)
                emitter.LeaFunctionParameter64(emitter.AssemblyVariableName(funcParSymbol));
            else if (symbol is ParentScopeVariable parentSymbol)
            {
                reg = emitter.Gather_LexicalParentStackframe(parentSymbol.LevelsDeep);
                emitter.LeaParentFunctionVariable64(emitter.AssemblyVariableName(symbol.Name, parentSymbol!.TheScopeStatement));
                cpu.FreeRegister(reg);
            }
            else if (symbol is FunctionSymbol funcSymbol)
                Compiler.Error("Not implemented yet. See Compiler_helper.cs>>VariableAccessAddressOf");
            else if (symbol is HardcodedVariable hardcodedSymbol)
                Compiler.Error("Not implemented yet. See Compiler_helper.cs>>VariableAccessAddressOf");
            else if (symbol is GroupSymbol groupSymbol)
                Compiler.Error("Not implemented yet. See Compiler_helper.cs>>VariableAccessAddressOf");
        }


        public void UnaryAssignment(Unary expr, Assignment assignment)
        {
            EmitExpression(assignment.RightOfEqualSignNode);
            EmitConversionCompatibleType(assignment.RightOfEqualSignNode, assignment.LeftOfEqualSignNode.ExprType);
            emitter.Push();

            Datatype exprDatatype = Datatype.Default;

            if (expr.RightNode is Grouping groupStmt)
            {
                EmitExpression(expr.RightNode);
                exprDatatype = groupStmt.ExprType;
            }
            else if (expr.RightNode is Variable theVariable)
            {
                VariableRead(theVariable);
                exprDatatype = theVariable.ExprType;
            }
            else if ((expr.RightNode is PropertyExpression propExpr) && expr.Operator.Contains(TokenType.Asterisk))
            {
                if (propExpr.ObjectNode is Variable objVar)
                {
                    PropertySet propSet = new PropertySet(propExpr, assignment.Operator, assignment.RightOfEqualSignNode);
                    propSet.Parent = propExpr.Parent;
                    VisitorPropertySet(propSet);
                    return;
                }
            }

            if (expr.Operator.Contains(TokenType.Asterisk))
            {
                // *a  (a = int*)
                if (exprDatatype.Contains(Datatype.TypeEnum.Pointer) && expr.Operator.Contains(TokenType.Asterisk))
                    emitter.StorePointingTo((exprDatatype.Base == null) ? Datatype.Default : exprDatatype.Base);
                // *a  (a = ptr)
                else if (exprDatatype.Contains(Datatype.TypeEnum.Integer) && expr.Operator.Contains(TokenType.Asterisk))
                    emitter.StorePointingTo(exprDatatype);
            } else
                Compiler.Error("UnaryAssignment must pop the assignment-value of the stack.");
        }


        // Array value is loaded (usually to register RAX) or stored (as part of an assignment)
        public void ArrayAccess(ArrayAccess arrayExpr, Assignment? assignment = null, bool addressOf = false)
        {
            var currentScope = arrayExpr.GetScope();
            if (arrayExpr.IndexNodes != null)
            {
                var memberDatatype = arrayExpr.MemberNode.ExprType;
                List<ulong>? theArrayNrs = arrayExpr.MemberNode.ExprType.ArrayNrs;

                string indexReg = cpu.GetRestoredRegister(arrayExpr);
                for (int i = 0; i < arrayExpr.IndexNodes.Count; i++)
                {
                    if (i > 0)
                        emitter.Push();  // save old index temp

                    var expr = arrayExpr.IndexNodes[i];
                    EmitExpression(expr);
                    EmitConversionCompatibleType(expr, Datatype.Default);
                    UInt64 multiplier = 1;

                    if (i > 0)
                        for (int j = i - 1; j < (theArrayNrs!.Count - 1); j++)
                            multiplier *= theArrayNrs[j];

                    if (multiplier > 1)
                    {
                        cpu.ReserveRegister("rdx");
                        emitter.CodeIR("mov", "rdx", $"{multiplier}");
                        emitter.CodeIR("mul", "rdx");   // rdx will be normally be destroyed anyway by the result being stored in rdx:rax
                        cpu.FreeRegister("rdx");
                    }
                    if (i > 0)
                        emitter.PopAdd(expr, expr.ExprType);
                }
                emitter.MoveCurrentToRegister(indexReg);
                int elementSizeInBytes = 0;

                EmitExpression(arrayExpr.MemberNode);   // the expression is emitted.

                var targetType = arrayExpr.MemberNode.ExprType.Base;
                elementSizeInBytes = targetType!.SizeInBytes;

                string baseReg = cpu.GetRestoredRegister(arrayExpr);
                emitter.MoveCurrentToRegister(baseReg);
                if (assignment != null)
                {
                    EmitExpression(assignment.RightOfEqualSignNode, targetType);
                    EmitConversionCompatibleType(assignment.RightOfEqualSignNode, targetType, copyDatatypeToSource: false);
                    emitter.StoreCurrentInBasedIndex(elementSizeInBytes, baseReg, indexReg, targetType);
                }
                else
                {
                    if (addressOf)
                    {
                        //if array[i] is a reference type, get the memoryPointer for that element. An array of class elements do not contain memory pointers, but the real instance.
                        if (targetType.IsReferenceType && (!targetType.isClass()))
                        {
                            emitter.LoadBasedIndexToCurrent(elementSizeInBytes, baseReg, indexReg, targetType);
                        }
                        else
                            emitter.LeaBasedIndex(elementSizeInBytes, baseReg, indexReg);
                    }
                    else
                    {
                        if (targetType.Contains(Datatype.TypeEnum.String) || elementSizeInBytes > 8)
                            emitter.LeaBasedIndexToCurrent(elementSizeInBytes, baseReg, indexReg, targetType);
                        else
                        {
                            emitter.LoadBasedIndexToCurrent(elementSizeInBytes, baseReg, indexReg, targetType);
                            emitter.SignExtend(targetType);
                        }
                    }
                }
                cpu.FreeRegister(baseReg);
                cpu.FreeRegister(indexReg);
            }
        }


        public void EmitConversionCompatibleType(Expression sourceExpr, Datatype destinationDatatype, bool copyDatatypeToSource = true)
        {
            if (sourceExpr is Literal literalExpr)
            {
                if (literalExpr.Value == null)
                    return;
            }

            Datatype sourceDatatype = sourceExpr.ExprType;

            if (destinationDatatype.Name == "string")
            {
                if (sourceDatatype.Contains(Datatype.TypeEnum.Integer))
                    emitter.IntegerToString(sourceExpr);
                else if (sourceDatatype.Contains(Datatype.TypeEnum.FloatingPoint))
                {
                    if (sourceDatatype.SizeInBytes == 4)
                        emitter.resizeCurrentFloatingPoint(4, 8); // convert from f32 to f64, because FloatToString only prints 64-bit float values.
                    emitter.FloatToString(sourceExpr);
                }
                else if (sourceDatatype.Contains(Datatype.TypeEnum.Boolean))
                    emitter.BooleanToString(sourceExpr);

                if (copyDatatypeToSource)
                    sourceExpr.ExprType = destinationDatatype;
            }
            else if (destinationDatatype.Contains(Datatype.TypeEnum.FloatingPoint) && sourceDatatype.Contains(Datatype.TypeEnum.Integer))
            {
                emitter.IntegerToFloat(destinationDatatype.SizeInBytes);
                if (copyDatatypeToSource)
                    sourceExpr.ExprType = destinationDatatype;
            }
            else if (destinationDatatype.Contains(Datatype.TypeEnum.Integer) && sourceDatatype.Contains(Datatype.TypeEnum.FloatingPoint))
            {
                emitter.FloatToInteger(sourceDatatype, destinationDatatype);
                if (copyDatatypeToSource)
                    sourceExpr.ExprType = destinationDatatype;
            }
            else if (sourceDatatype.Contains(Datatype.TypeEnum.Integer) && destinationDatatype.Contains(Datatype.TypeEnum.Integer) &&
                (destinationDatatype.SizeInBytes < sourceDatatype.SizeInBytes ||
                 destinationDatatype.Contains(Datatype.TypeEnum.Signed) != sourceDatatype.Contains(Datatype.TypeEnum.Signed)))
            {
                // A negative i8 in an u8 or u32 must become positive.
                emitter.resizeCurrent(destinationDatatype);
            }
            else if (sourceDatatype.Contains(Datatype.TypeEnum.FloatingPoint) && destinationDatatype.Contains(Datatype.TypeEnum.FloatingPoint) && (destinationDatatype.SizeInBytes != sourceDatatype.SizeInBytes))
            {
                emitter.resizeCurrentFloatingPoint(sourceDatatype.SizeInBytes, destinationDatatype.SizeInBytes);
            }
        }

        public bool IsUnaryAddressOf(Expression expr)
        {
            if (expr is Unary unaryExpr)
                return unaryExpr.Operator.Contains(TokenType.Ampersand);
            return false;
        }

    }
}
