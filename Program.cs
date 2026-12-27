using System.Diagnostics;

namespace GroundCompiler
{
    public class Program
    {
        required public CompilationSession theSession;
        private string currentDir = System.IO.Directory.GetCurrentDirectory();


        static void Main(string[] args)
        {
            string currentDir = System.IO.Directory.GetCurrentDirectory();
            string fileName, fullPath;
            CompilationSession session = new CompilationSession(OperatingSystem.IsLinux());
            if (args.Length == 0)
            {
#if DEBUG
                fileName = "bertus_sdl3.g";
                //fileName = "bertus_raylib.g";
                //fileName = "bugs_sdl3.g";
                //fileName = "bugs_raylib.g";
                //fileName = "fire_sdl3.g";
                //fileName = "fire_raylib.g";
                //fileName = "game_of_life_sdl3.g";
                //fileName = "game_of_life_raylib.g";
                //fileName = "gpu_circles_raylib.g";
                //fileName = "gpu_circles_sdl3.g";
                //fileName = "gpu_fireworks_raylib.g";
                //fileName = "gpu_fireworks_sdl3.g";
                //fileName = "gpu_spiral_raylib.g";
                //fileName = "gpu_spiral_sdl3.g";
                //fileName = "gpu_tempotypen.g";
                //fileName = "hexacubes_sdl3.g";
                //fileName = "hexacubes_raylib.g";
                //fileName = "high_noon_sdl3.g";
                //fileName = "high_noon_raylib.g";
                //fileName = "jump_sdl3.g";
                //fileName = "jump_raylib.g";
                //fileName = "box2d_tennis_sdl3.g";
                //fileName = "box2d_tennis_raylib.g";
                //fileName = "3d_sdl3.g";
                //fileName = "3d_raylib.g";
                //fileName = "memory_sdl3.g";
                //fileName = "memory_raylib.g";
                //fileName = "mode7_sdl3.g";
                //fileName = "mode7_raylib.g";
                //fileName = "mode7_optimized1_sdl3.g";
                //fileName = "mode7_optimized1_raylib.g";
                //fileName = "mode7_optimized2_sdl3.g";
                //fileName = "mode7_optimized2_raylib.g";
                //fileName = "plasma_sdl3.g";
                //fileName = "plasma_raylib.g";
                //fileName = "plasma_non_colorcycling_sdl3.g";
                //fileName = "plasma_non_colorcycling_raylib.g";
                //fileName = "racer_sdl3.g";
                //fileName = "racer_raylib.g";
                //fileName = "raylib_cosmic.g";
                //fileName = "raylib_cube.g";
                //fileName = "raylib_fireball.g";
                //fileName = "raylib_intercircles.g";
                //fileName = "raylib_intro.g";
                //fileName = "raylib_loga.g";
                //fileName = "raylib_octahedralis.g";
                //fileName = "raylib_plasma.g";
                //fileName = "raylib_quantum.g";
                //fileName = "raylib_rubbercube.g";
                //fileName = "raylib_slitscan.g";
                //fileName = "raylib_starfall.g";
                //fileName = "raylib_sunsprite.g";
                //fileName = "raylib_water.g";
                //fileName = "raylib_zoom.g";
                //fileName = "snake_sdl3.g";
                //fileName = "snake_raylib.g";
                //fileName = "snippet_circles_sdl3.g";
                //fileName = "snippet_circles_raylib.g";
                //fileName = "snippet_fern_sdl3.g";
                //fileName = "snippet_fern_raylib.g";
                //fileName = "snippet_spiral_sdl3.g";
                //fileName = "snippet_spiral_raylib.g";
                //fileName = "snippet_squares_sdl3.g";
                //fileName = "snippet_squares_raylib.g";
                //fileName = "sudoku.g";
                //fileName = "tetrus_sdl3.g";
                //fileName = "tetrus_raylib.g";
                //fileName = "smoothscroller.g";
                //fileName = "electronic_life.g";
                //fileName = "connect4_sdl3.g";
                //fileName = "cpu_fireworks_sdl3.g";
                //fileName = "star_taste_sdl3.g";
                //fileName = "trackerplayer.g";
                //fileName = "win32_screengrab.g";
                //fileName = "win32_chess.g";
                //fileName = "unittests.g";

                fullPath = Path.GetFullPath(Path.Combine(currentDir, $"../../Examples/{fileName}"));
                if (!File.Exists(fullPath)) { fullPath = Path.GetFullPath(Path.Combine(currentDir, $"../../Test/{fileName}")); }
                fileName = Path.GetFileNameWithoutExtension(fullPath);

                //session.CompileForLinux = true;    // Cross Compilation (generate Linux Output on a Windows)
                //session.WriteAST = true;
                session.RunAfterCompilation = true;
#else
                Console.WriteLine("GroundCompiler. Error: provide a filename with extension .g");
                return;
#endif
            }
            else
            {
                fileName = args[0];
                fullPath = Path.GetFullPath(Path.Combine(currentDir, fileName));
                if (!File.Exists(fullPath)) { fullPath = Path.GetFullPath(Path.Combine(currentDir, $"GroundCode/{fileName}")); }
                if (!File.Exists(fullPath)) { fullPath = Path.GetFullPath(Path.Combine(currentDir, $"Examples/{fileName}")); }
                if (!File.Exists(fullPath)) { Console.WriteLine($"GroundCompiler. Error: cannot find {fileName}"); return; }
                fileName = Path.GetFileNameWithoutExtension(fullPath);

                if (args.Length > 1)
                    session.CompileForLinux = !(args[1].ToLower() == "windows");
            }

            session.PushSourcecodeFile(fileName, fullPath, File.ReadAllText(fullPath));
            Program compilation = new() { theSession = session };
            compilation.Build();
        }


        public void Build()
        {
            theSession.PreProcessor = new PreProcessor(theSession);

            Console.WriteLine("*** Step 1: Lexer. Convert sourcecode to tokens.");
            theSession.Lexer = new Lexer(theSession);
            theSession.Tokens = theSession.Lexer.GetTokens().ToList();

            Console.WriteLine("*** Step 2: Parser: Convert tokens into an Abstract Syntax Tree.");
            theSession.Parser = new Parser(theSession, theSession.Tokens);
            theSession.AST = theSession.Parser.GetAbstractSyntaxTree();

            Console.WriteLine("*** Step 3a: Type Checker. Initialize the Abstract Syntax Tree.");
            TypeChecker.Initialize(theSession.AST);
            Console.WriteLine("*** Step 3b: Type Checker. Evaluate the Abstract Syntax Tree.");     
            TypeChecker.Evaluate(theSession.AST);

            Console.WriteLine("*** Step 4: Optimizer. Literal folding, Unused variable removal, etc...Optimize the AST.");
            Optimizer.Optimize(theSession.AST);

            Console.WriteLine("*** Step 5: Compiler. Convert AST to x86-64 assembly.");
            theSession.Compiler = new Compiler(theSession);
            theSession.GeneratedCode = theSession.Compiler.GenerateAssembly(theSession.AST);

            if (theSession.WriteAST)
            {
                Console.WriteLine($"*** {theSession.Compiler.emitter.WriteAstEmitCounter} lines generated");
                WriteAST(theSession.AST);
            }

            Console.WriteLine("*** Assemble with FASM.");
            Assemble();

            if (theSession.RunAfterCompilation)
            {
                Console.WriteLine("*** Run the executable.");
                RunExecutable();
            }
        }


        public void Assemble()
        {
            string outputFilepath = Path.GetFullPath(Path.Combine(currentDir, $"{theSession.SourceFilename}"));
            string outputAsmFilepath = $"{outputFilepath}.asm";

            File.WriteAllText(outputAsmFilepath, theSession.GeneratedCode);

            if (theSession.IsCurrentlyOnWindows && theSession.CompileForLinux)
                return; // Compiling for Linux on Windows does not need to go further then code generation.

            Console.WriteLine("*** Start assembler.");

            string assemblerFilename = "";
            string assemblerParameters = "";

            if (theSession.CompileForLinux)
            {
                assemblerFilename = "nasm";
                assemblerParameters = $"-f elf64 {outputAsmFilepath} -o {outputFilepath}.o";
            } 
            else
            {
                if (theSession.CompileForNASM)
                {
                    assemblerFilename = "nasm.exe";
                    assemblerParameters = $"-f win64 {outputAsmFilepath} -o {outputFilepath}.obj";
                }
                else
                {
                    assemblerFilename = "fasm2\\fasm2.cmd";
                    assemblerParameters = $"{outputAsmFilepath}";
                }
            }

            var startInfo = new ProcessStartInfo
            {
                FileName = assemblerFilename,
                Arguments = assemblerParameters,
                WorkingDirectory = currentDir
            };

            ProcessStartInfo info = startInfo;
            Process p = new Process();
            p.StartInfo = info;
            p.Start();
            p.WaitForExit();

            if (theSession.IsCurrentlyOnLinux)
            {
                List<string> libsToLink = new List<string>();
                foreach (var item in theSession.PreProcessor.Libraries) {
                    if (item.Item3 != "")
                        libsToLink.Add(item.Item3);
                }
                string allLibs = string.Join(" ", libsToLink.Select(lib => $"-l{lib}"));
                string processStart = $"{outputFilepath}.o -o {outputFilepath} -lm -lpthread -ldl -lrt {allLibs} -no-pie";
                Console.WriteLine($"gcc {processStart}");
                info = new ProcessStartInfo("gcc", processStart);
                info.WorkingDirectory = currentDir;
                p = new Process();
                p.StartInfo = info;
                p.Start();
                p.WaitForExit();
            }
        }


        public void RunExecutable()
        {
            if (theSession.IsCurrentlyOnLinux)
            {
                Console.WriteLine($"*** Starting {theSession.SourceFilename}\r\n");
                string startupFilename = Path.GetFullPath(Path.Combine(currentDir, $"{theSession.SourceFilename}"));
                var psi = new ProcessStartInfo(startupFilename);
                var process = Process.Start(psi);
                process?.WaitForExit();
            }
            else
            {
                Console.WriteLine($"*** Starting {theSession.SourceFilename}.exe\r\n");
                string startupFilename = Path.GetFullPath(Path.Combine(currentDir, $"{theSession.SourceFilename}.exe"));
                Process.Start(new ProcessStartInfo(startupFilename)); // { UseShellExecute = true });
            }
        }


        public void WriteAST(Statements.ProgramNode programNode)
        {
            string outputFilepath = Path.GetFullPath(Path.Combine(currentDir, $"{theSession.SourceFilename}.ast.txt"));
            var astPrinter = new AbstractSyntaxTreePrinter(theSession.AstCodeTracker);
            File.WriteAllText(outputFilepath, astPrinter.PrintTree(programNode));
            //File.WriteAllText(Path.GetFullPath(Path.Combine(currentDir, $"{theSession.SourceFilename}.g")), theSession.SourceCode);
            Console.WriteLine($"*** AST written to {outputFilepath}");
        }
    }
}
