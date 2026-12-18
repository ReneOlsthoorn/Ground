using GroundCompiler.Statements;

namespace GroundCompiler
{
    public class EmittedClass
    {
        public string ClassName;
        public ClassStatement ClassStatement { get; set; }
        public CodeEmitter Emitter { get; set; }
        public Action<FunctionStatement>? MethodCallback = null;     // callback which is called as main-part of the code generation.

        public EmittedClass(ClassStatement classStatement, CodeEmitter emitter, string? name = null)
        {
            this.ClassStatement = classStatement;
            Emitter = emitter;
            ClassName = (name != null) ? name : this.ClassStatement.Name.Lexeme;
        }

        public int AmountStackSpaceToReserve() => ClassStatement.SizeInBytes();

        public void EmitClassNameLabel()
        {
            Emitter.InsertLabel(Emitter.ConvertToAssemblyFunctionName(ClassName));
        }

        public void Emit_Equ_InstanceVariables()
        {
            List<LocalVariableSymbol> theVariables = this.ClassStatement.GetScope()!.GetVariableSymbols();

            int offset = 0;
            foreach (var varSymbol in theVariables)
            {
                int sizeOfVariable = varSymbol.DataType.SizeInBytes;
                int sizeOfFirstVariable = sizeOfVariable;

                // It appears that the alignment is dependant on the size of the subitems. So the alignment will look at the first variable in case of a class.
                if (varSymbol.DataType.isClass())
                {
                    var subClsStmt = varSymbol.DataType.Properties["classStatement"] as ClassStatement;
                    List<LocalVariableSymbol> theSubVariables = subClsStmt.GetScope()!.GetVariableSymbols();
                    sizeOfFirstVariable = theSubVariables[0].DataType.SizeInBytes;
                } 
                int sizeAddedForAlignment = this.ClassStatement.Align(sizeOfFirstVariable, offset);
                offset += sizeAddedForAlignment;
                Emitter.WriteEqu($"{varSymbol.Name}@{ClassName}", offset);
                offset += sizeOfVariable;
            }
        }

        public void Emit()
        {
            Emit_Equ_InstanceVariables();

            foreach (var aFunctionStatement in ClassStatement.FunctionNodes)
            {
                var funcStatement = aFunctionStatement;
                var emittedProcedure = new EmittedProcedure(functionStatement: funcStatement, classStatement: this.ClassStatement, Emitter);
                emittedProcedure.MainCallback = () =>
                {
                    MethodCallback?.Invoke(funcStatement);
                };
                emittedProcedure.Emit();
            }

            Emitter.Writeline($"; Class {ClassName}  Size: {this.AmountStackSpaceToReserve()}");
        }

    }
}
