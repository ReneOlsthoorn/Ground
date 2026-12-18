
namespace GroundCompiler
{
    public class AstCodeTracker
    {
        public long largestId;
        public Dictionary<long, AstNode> GeneratedCode;

        private readonly Stack<AstNode> activeNodes;

        public AstCodeTracker()
        {
            activeNodes = new();
            GeneratedCode = new Dictionary<long, AstNode>();
            largestId = 0;
        }

        public void Enter(AstNode node)
        {
            activeNodes.Push(node);
        }

        public void Exit(AstNode node)
        {
            if (activeNodes.Count > 0)
                activeNodes.Pop();
        }

        public void AddGeneratedCode(long orderNr, object theLine)
        {
            if (activeNodes.Count == 0)
                Compiler.Error("No node when adding generated code.");

            AstNode node = activeNodes.Peek();
            node.GeneratedCode[orderNr] = theLine;
            GeneratedCode[orderNr] = node;
            if (orderNr > largestId)
                largestId = orderNr;
        }
    }
}
