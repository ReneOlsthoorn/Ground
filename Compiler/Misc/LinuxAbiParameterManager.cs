using GroundCompiler.Expressions;
using GroundCompiler.Statements;

namespace GroundCompiler;

public class LinuxAbiParameterManager
{
    /* The System V AMD64 ABI is difficult.
     * Large structs > 16 bytes is stored on the stack.
     * Struct > 8 bytes <= 16 bytes is stored in two registers. You cannot distribute them over a register and the stack.
     * Struct <= 8 bytes must be integer if one value is integer. If all is float, than it is a float register.
     * A struct of 9-16 bytes with mixed integer/float eightbytes (MEMORY class) is stored on the stack too.
     * See ClassStatement.GetLinuxStructClass() for the eightbyte classification.
     */
    
    private CPU_X86_64 cpu;
    private CodeEmitter emitter;
    public int integerRegisterIndex = 0; // 6 registers, rdi, rsi, rdx, rcx, r8, r9
    public int floatRegisterIndex = 0;  // 8 registers xmm0-xmm7
    public int nrRegistersOnStack = 0; // remaining parameters are put on the stack. This is the number of 64 bit stack elements
    public DllFunctionSymbol dllFunctionSymbol;
    public List<string> registerAllocation;
    public int totalStackByteSize = 0;

    public LinuxAbiParameterManager(CPU_X86_64 theCpu,  CodeEmitter theEmitter, DllFunctionSymbol theDllFunctionSymbol)
    {
        this.cpu = theCpu;
        this.emitter = theEmitter;
        integerRegisterIndex = 0;
        floatRegisterIndex = 0;
        totalStackByteSize = 0;
        nrRegistersOnStack = 0;
        this.dllFunctionSymbol = theDllFunctionSymbol;
        registerAllocation = new List<string>();
    }

    public void getFloatRegister(FunctionParameter par)
    {
        // xmm0 t/m xmm7
        if (floatRegisterIndex > 7 || (floatRegisterIndex == 7 && par.Properties.ContainsKey(FunctionParameterPropKey.LinuxTwoRegisterParameter)))
        {
            par.Properties[FunctionParameterPropKey.LinuxNormalParameterOnStack] = true;
            nrRegistersOnStack++;
            par.Properties[FunctionParameterPropKey.LinuxParameterStackOffset] = totalStackByteSize;
            totalStackByteSize += 8;
        }
        else
        {
            string theRegister = $"xmm{floatRegisterIndex}";
            registerAllocation.Add(theRegister);
            floatRegisterIndex++;
        }
    }

    public void getIntegerRegister(FunctionParameter par)
    {
        // Bij een LinuxTwoRegisterParameter mag je de parameter niet splitsen over een register en de stack. 

        // 0=rdi  1=rsi  2=rdx  3=rcx  4=r8  5=r9
        if (integerRegisterIndex > 5 || (integerRegisterIndex == 5 && par.Properties.ContainsKey(FunctionParameterPropKey.LinuxTwoRegisterParameter)))
        {
            par.Properties[FunctionParameterPropKey.LinuxNormalParameterOnStack] = true;
            nrRegistersOnStack++;
            par.Properties[FunctionParameterPropKey.LinuxParameterStackOffset] = totalStackByteSize;
            totalStackByteSize += 8;
        }
        else
        {
            string theRegister = "";
            switch (integerRegisterIndex)
            {
                case 0:
                    theRegister = "rdi";
                    break;
                case 1:
                    theRegister = "rsi";
                    break;
                case 2:
                    theRegister = "rdx";
                    break;
                case 3:
                    theRegister = "rcx";
                    break;
                case 4:
                    theRegister = "r8";
                    break;
                case 5:
                    theRegister = "r9";
                    break;
            }
            registerAllocation.Add(theRegister);
            integerRegisterIndex++;
        }
    }

    // True when enough registers of the right class are left for this parameter.
    // A two-register parameter needs two registers of the same class; it can never be split
    // over a register and the stack.
    private bool registersAvailable(bool willBeFloat, bool twoRegisters)
    {
        int needed = twoRegisters ? 2 : 1;
        if (willBeFloat)
            return (floatRegisterIndex + needed) <= 8;    // xmm0-xmm7
        return (integerRegisterIndex + needed) <= 6;      // rdi, rsi, rdx, rcx, r8, r9
    }

    // Places the whole parameter in the reserved stack area. Every stack argument occupies
    // a multiple of 8 bytes, so the offset of the next argument stays 8-byte aligned.
    private void putParameterOnStack(FunctionParameter par, int nrBytes)
    {
        par.Properties[FunctionParameterPropKey.LinuxLargeParameterOnStack] = true;
        par.Properties[FunctionParameterPropKey.LinuxParameterStackOffset] = totalStackByteSize;
        par.Properties[FunctionParameterPropKey.LinuxParameterNrBytes] = nrBytes;
        totalStackByteSize += (nrBytes + 7) & ~7;
        nrRegistersOnStack++;
    }

    public void Load(List<Expression> argNodes, List<FunctionParameter> functionParameters)
    {
        totalStackByteSize = 0;

        CheckForLargeResult();
        foreach (FunctionParameter par in functionParameters)
        {
            Datatype dt = par.TheType;

            if (dt.isClass())
            {
                // als je een class in een parameter zet, dan is het altijd een struct.
                int nrBytes = dt.SizeInBytes;
                var classStatement = dt.Properties["classStatement"] as ClassStatement;
                ClassStatement.LinuxStructClass structClass = classStatement!.GetLinuxStructClass();

                if (structClass == ClassStatement.LinuxStructClass.MEMORY || nrBytes > 16)
                {
                    // Larger than 16 bytes, or a 9-16 byte struct with mixed integer/float eightbytes:
                    // the whole parameter goes on the stack.
                    putParameterOnStack(par, nrBytes);
                    continue;
                }

                bool willBeFloatParameter = (structClass == ClassStatement.LinuxStructClass.SSE);

                if (nrBytes <= 8)
                {
                    if (registersAvailable(willBeFloatParameter, twoRegisters: false))
                    {
                        par.Properties[FunctionParameterPropKey.LinuxOneRegisterParameter] = nrBytes;
                        if (willBeFloatParameter)
                            getFloatRegister(par);
                        else
                            getIntegerRegister(par);
                    }
                    else
                    {
                        // No register left of the right class: the whole parameter goes on the stack.
                        putParameterOnStack(par, nrBytes);
                    }
                    continue;
                }

                // 9-16 bytes: two registers of the same class.
                if (registersAvailable(willBeFloatParameter, twoRegisters: true))
                {
                    par.Properties[FunctionParameterPropKey.LinuxTwoRegisterParameter] = nrBytes;
                    if (willBeFloatParameter)
                    {
                        getFloatRegister(par);
                        getFloatRegister(par);
                    }
                    else
                    {
                        getIntegerRegister(par);
                        getIntegerRegister(par);
                    }
                }
                else
                {
                    // Not enough registers left for the pair: the whole parameter goes on the stack.
                    putParameterOnStack(par, nrBytes);
                }
                continue;
            }

            if (dt.Contains(Datatype.TypeEnum.FloatingPoint))
                getFloatRegister(par);
            else
                getIntegerRegister(par);
        }

        if (totalStackByteSize > 0)
            totalStackByteSize = (totalStackByteSize + 15) & ~15;
    }

    public void CheckForLargeResult()
    {
        if (dllFunctionSymbol.FunctionStmt.ResultDatatype?.isClass() ?? false)
        {
            int nrBytes = dllFunctionSymbol.FunctionStmt.ResultDatatype.SizeInBytes;
            var classStatement = dllFunctionSymbol.FunctionStmt.ResultDatatype.Properties["classStatement"] as ClassStatement;

            // In the System V AMD64 ABI, a result larger than 16 bytes is generally returned through a hidden pointer to caller-allocated memory, passed as the first argument in RDI.
            // The same is true for MEMORY class results (mixed eightbytes), whatever their size is.
            bool hiddenPointerNeeded = (nrBytes > 16) ||
                (classStatement != null && classStatement.GetLinuxStructClass() == ClassStatement.LinuxStructClass.MEMORY);

            if (hiddenPointerNeeded)
            {
                emitter.ReserveOnStack(nrBytes, "rdi");
                this.integerRegisterIndex++;
            }
        }
    }
}