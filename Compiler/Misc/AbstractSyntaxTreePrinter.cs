using System.Text;
using GroundCompiler.Expressions;
using GroundCompiler.Statements;

namespace GroundCompiler
{
    public class AbstractSyntaxTreePrinter
    {
        /* The AST and the generated code can be printed together. The order of the generated code is leading.
         * For instance, parameters are pushed in reverse order, so the nodes are also reversed.
         * The printing does a run once. If generated code is missed, it will be printed in the parent node.
         */

        AstCodeTracker? theAstCodeTracker;
        public AbstractSyntaxTreePrinter(AstCodeTracker? astCodeTracker)
        {
            theAstCodeTracker = astCodeTracker;
        }

        // Tree-like debug output. PrintTree walks the tree via the AstNode.Nodes property and prints every
        // Statement, Expression and AstNode indented, one per line, with a short description.
        public string PrintTree(ProgramNode node)
        {
            long idNr = -1;
            NextId(ref idNr);
            var builder = new StringBuilder();
            AppendProgramNodeTree(node, builder, 0, ref idNr);
            if (idNr <= theAstCodeTracker?.largestId)
                Compiler.Error($"Got stuck at {idNr} of {theAstCodeTracker?.largestId} elements.");
            return builder.ToString();
        }

        private void NextId(ref long idNr)
        {
            idNr++;
            if (!theAstCodeTracker?.GeneratedCode.ContainsKey(idNr) ?? false)
                return;

            LinearIR? genCodeline = (theAstCodeTracker?.GeneratedCode[idNr]?.GeneratedCode[idNr] ?? null) as LinearIR;
            if (genCodeline != null)
                if (genCodeline.IsEmpty())
                    NextId(ref idNr);
        }

        private bool GatherGeneratedCode(ref long idNr, AstNode node, string theIndent, StringBuilder builder)
        {
            bool result = false;
            bool giveChance = true;
            while (giveChance)
            {
                string? genCodeToPrint = node.GetGeneratedCodeId(idNr);
                if (genCodeToPrint != null)
                {
                    builder.Append($"{theIndent}{idNr.ToString("00000")}: " + genCodeToPrint);
                    NextId(ref idNr);
                    result = true;
                }
                else
                    giveChance = false;
            }
            return result;
        }

        private void AppendProgramNodeTree(ProgramNode node, StringBuilder builder, int indentLevel, ref long idNr)
        {
            builder.AppendLine(DescribeNode(node));
            GatherGeneratedCode(ref idNr, node, "", builder);
            foreach (AstNode child in node.Nodes)
            {
                AppendTree(child, builder, indentLevel + 1, ref idNr, allowClassesAndFunctions: false);
                GatherGeneratedCode(ref idNr, node, "", builder);
            }
            builder.AppendLine("");

            var functions = node.Scope.GetFunctionStatements();
            var classes = node.Scope.GetClassSymbols();

            foreach (var f in functions)
            {
                builder.AppendLine("");
                AppendTree(f, builder, 0, ref idNr, allowClassesAndFunctions: true);
                GatherGeneratedCode(ref idNr, node, "", builder);

                var keys = GetUnderlyingIds(f);
                if (keys.Contains(idNr))
                    Compiler.Error("Generated function code not printed.");
            }

            foreach (var c in classes)
            {
                builder.AppendLine("");
                var clsStmt = c.ClassStatement;

                string theName = clsStmt.Name.Lexeme;

                var keys = GetUnderlyingIds(clsStmt);
                if (keys.Count == 0 || (keys.Contains(idNr) && keys.Max() > idNr))
                {
                    AppendTree(clsStmt, builder, 0, ref idNr, allowClassesAndFunctions: true);
                    GatherGeneratedCode(ref idNr, node, "", builder);
                }
                else
                    Compiler.Error("Class sync error");
            }
        }

        private HashSet<long> GetUnderlyingIds(AstNode node)
        {
            HashSet<long> result = new();
            foreach (var n in node.AllNodes())
                result.UnionWith(n.GeneratedCode.Keys);
            return result;
        }

        private void AppendTree(AstNode node, StringBuilder builder, int indentLevel, ref long idNr, bool allowClassesAndFunctions)
        {
            if (!allowClassesAndFunctions && (node is ClassStatement or FunctionStatement))
                return;

            string theIndent = new string(' ', indentLevel * 2);
            builder.Append(theIndent);
            string description = DescribeNode(node);
            if (node is Binary binStmt)
                description += $"  ({binStmt.Operator.LineLocation()})";
            builder.AppendLine(description);

            GatherGeneratedCode(ref idNr, node, theIndent, builder);
            IEnumerable<AstNode> nodeList = node.Nodes;
            if (node is FunctionCall)
                nodeList = nodeList.Reverse();

            foreach (AstNode child in nodeList)
            {
                AppendTree(child, builder, indentLevel + 1, ref idNr, allowClassesAndFunctions);
                GatherGeneratedCode(ref idNr, node, theIndent, builder);
            }

            // At this moment, the tree is printed, but because the tree is perhaps no mirror of the generated code,
            // we check if generated code needs to be printed at base level. We do not want the nodes to be printed again.
            var allKeys = GetUnderlyingIds(node);
            while (allKeys.Count > 0 && (allKeys.Max() > idNr) && (!allKeys.Contains(idNr)))
            {
                builder.Append($"{idNr.ToString("00000")}: " + theAstCodeTracker?.GeneratedCode[idNr].GeneratedCode[idNr] ?? "");
                NextId(ref idNr);
            }
            while (allKeys.Contains(idNr))
            {
                var tmpNode = theAstCodeTracker?.GeneratedCode[idNr];
                var functionStmt = tmpNode?.FindParentType(typeof(FunctionStatement)) as FunctionStatement;
                if ((functionStmt != null && !(functionStmt is ProgramNode)) && !allowClassesAndFunctions)
                    break;
                var classStmt = tmpNode?.FindParentType(typeof(ClassStatement)) as ClassStatement;
                if ((classStmt != null) && !allowClassesAndFunctions)
                    break;
                builder.Append($"{theIndent}{idNr.ToString("00000")}: " + tmpNode?.GeneratedCode[idNr]);
                NextId(ref idNr);
            }
        }

        private string DescribeNode(AstNode node)
        {
            switch (node)
            {
                case ProgramNode:
                    return "Program";
                case BlockStatement:
                    return "Block";
                case VarStatement varStmt:
                    return $"VarStmt({varStmt.ResultType.Name})  {varStmt.Name.Lexeme}";
                case IfStatement:
                    return "If";
                case WhileStatement whileStmt:
                    return (whileStmt.IncrementNode != null) ? "For" : "While";
                case ExpressionStatement:
                    return "ExprStmt";
                case ReturnStatement:
                    return "Return";
                case BreakStatement:
                    return "Break";
                case ContinueStatement:
                    return "Continue";
                case AssemblyStatement:
                    return "Assembly";
                case PokeStatement pokeStmt:
                    return $"Poke  {pokeStmt.SizeType.Name} {pokeStmt.VariableName}";
                case DllStatement dllStmt:
                    return $"Dll  {dllStmt.GroupName} {dllStmt.FunctionStmtNode.Name.Lexeme}";
                case ClassStatement classStmt:
                    return $"Class  {classStmt.Name.Lexeme}";
                case GroupStatement groupStmt:
                    return $"Group  {groupStmt.Name.Lexeme}";
                case FunctionStatement funcStmt:
                    return $"Function  {funcStmt.Name.Lexeme}({DescribeParameters(funcStmt)}) : {funcStmt.ResultDatatype?.Name ?? "void"}";

                case Literal literal:
                    return $"Literal({literal.ExprType.Name})  {DescribeLiteralValue(literal)}";
                case Variable variable:
                    return $"Id({variable.ExprType.Name})  {variable.Name.Lexeme}";
                case Binary binary:
                    return $"Binary({binary.ExprType.Name})  {binary.Operator.Lexeme}";
                case Unary unary:
                    return $"Unary  {unary.Operator.Lexeme}{(unary.Postfix ? " (postfix)" : "")}";
                case Assignment assignment:
                    return $"Assignment  {assignment.Operator.Lexeme}";
                case Grouping:
                    return "Grouping";
                case FunctionCall functionCall:
                    return $"Call({functionCall.ExprType.Name})  {DescribeFunctionCallName(functionCall)}";
                case PropertyExpression propertyGet:
                    return $"PropertyGet  {propertyGet.Name.Lexeme}";
                case PropertySet propertySet:
                    return $"PropertySet  {propertySet.PropExpr.Name.Lexeme}";
                case Expressions.List:
                    return "List";
                case ArrayAccess:
                    return "ArrayAccess";
                case ThisExpression:
                    return "This";

                default:
                    return node.GetType().Name;
            }
        }

        private string DescribeLiteralValue(Literal literal)
        {
            if (literal.Value == null)
                return "null";

            if (literal.ExprType.Name == "string")
                return $"\"{Utils.StringAsDebug(literal.Value.ToString())}\"";

            return literal.Value.ToString() ?? "";
        }

        private string DescribeFunctionCallName(FunctionCall functionCall)
        {
            return functionCall.FunctionNameNode switch
            {
                Variable variable => variable.Name.Lexeme,
                PropertyExpression property => property.Name.Lexeme,
                _ => functionCall.FunctionNameNode?.GetType().Name ?? "?"
            };
        }

        private string DescribeParameters(FunctionStatement funcStmt)
        {
            return string.Join(", ", funcStmt.Parameters.Select(p => $"{p.TheType.Name} {p.Name}"));
        }

    }

}
