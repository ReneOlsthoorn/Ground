# Ground

This is the compiler for the programming language `Ground` for Linux and Windows that promotes high performance 
computing. It allows mixing high-level programming constructs with x86-64. The assembly can be added anywhere in the 
Ground code, so the programmer stays in control of the CPU.  
  
Ground supports classes, functions and arrays, statements like `if`, `for` and `while`, datatypes 
like `int`, `float`, `byte`, `string`. See the [manual](manual.md) for syntax examples.  
  
Ground variables can be referenced in the inserted assembly by using the generated symbolic constants. The compiler 
itself is written in C# and generates x86-64 assembly which is assembled by [NASM](https://www.nasm.us/).  
The generated code is poured into an assembly template which can be freely chosen. This will result in small executable 
files when the template is chosen wisely. For instance, there is a console template which opens the console, but 
also a `SDL3` and `raylib` template which doesn't have a console. You can also create your own template.  
  
The `hello-world.g` is 43 bytes, the generated `hello-world.exe` is 4k on Windows and 21k on Linux.  
Ground executable files on Windows will be small because most external code is loaded at load-time. The usage of the 
known system DLLs, like `ucrtbase` or `msvcrt`, is promoted. No Visual C++ redistributable installations are needed.  
Several game examples are included with Ground, like racer.g:
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Racer.gif?raw=true" width="500" />
</p>

It's easy in Ground to replace a statement with x86-64. For example, we have the following code in mode7.g:
```
		for (x in 0..< SCREEN_WIDTH) {
			float fSampleWidth = x / SCREEN_WIDTH_F;
			float fSampleX = fStartX + ((fEndX - fStartX) * fSampleWidth);
```

We can replace a statement with x86-64:
```
		for (x in 0..< SCREEN_WIDTH) {
			float fSampleWidth = x / SCREEN_WIDTH_F;
			//float fSampleX = fStartX + ((fEndX - fStartX) * fSampleWidth);
			float fSampleX;
			asm {
				movq xmm2, [fStartX@main]
				movq xmm1, [fEndX@main]
				subsd xmm1, xmm2
				movq xmm0, [fSampleWidth@main]
				mulsd xmm0, xmm1
				addsd xmm0, xmm2
				movq [fSampleX@main], xmm0
			}
```

The `asm` block is literally copied to the assembler. If you want, you can inspect the generated .asm file to see 
every detail. Reading it will give you insight into the way an executable is created on Linux or Windows.  
You are shielded from the [Linux ELF format](https://wiki.osdev.org/ELF) or
[Windows PE format](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format) but knowledge of the foreign 
function interface (FFI) like [Linux System V AMD64 abi](https://refspecs.linuxbase.org/elf/x86_64-abi-0.99.pdf) or 
[Windows x64 calling convention](https://learn.microsoft.com/en-us/cpp/build/x64-calling-convention) cannot be avoided.  

### How to run Ground on Windows
In your `Ground` root folder you have a file named `LoadResourcesWindows.bat`. Run it.  
It will unzip `.\Resources\GroundResources.zip` and download the needed DLLs, like SDL3, from trusted repositories 
like MSYS2 or Github.  
After this is done, Run `Visual Studio 2026` and open `GroundCompiler.slnx`. Hit the Play button in Visual Studio and 
the game Bertus should compile and run.
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Bertus.gif?raw=true" width="500" /><br/>
</p>

### How to run Ground on Linux / Manjaro
In your `Ground` root folder you have a file named `LoadResourcesLinux.sh`. Run it.  
Ground needs several libraries and packages. The following packages need to be installed on Manjaro:
* sudo pacman -S nasm
* other needed libraries are: dotnet-sdk, base-devel, sdl3_image, sdl3_mixer, raylib, box2d

The `Examples` folder contains the programs that work both Windows and Linux. A good Free IDE to use for compiling and 
running Ground is [Passenger](https://passenger-ide.net/).

### Running other examples
When the resources are downloaded, you can change line 24 in Program.cs `fileName = "bertus.g";` to 
`fileName = "mode7.g";` to run the Mode7 example. See the comment on line 24 for more filenames of examples. The mode7.g 
is the unoptimized version. The innerloop needs 5ms (on my machine with a Ryzen 7 5700g) to complete each frame. 
The mode7_optimized is the optimized version and has an innerloop of 1ms.
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Mode7.png?raw=true" width="500" /><br/>
</p>

### Ground Cause
Your PC has a treasure: a CPU which can execute code incredibly fast using a language called `x86-64` 
assembly. It has approx. 774 different instructions. Are you familiar with them?  
For instance "sqrtsd", which does a floating point square root calculation. Did you ever use it?  
While learning the Amiga Protracker format, I found C# code that could read a mod file. It does the necessary BigEndian 
conversion like this:
```
var data = base.ReadBytes(4);
Array.Reverse(data);
return BitConverter.ToInt32(data, 0);
```
In x86-64, this functionality is done with one statement:
```
bswap eax
```
Does `Kotlin`, `Java` or `C#` allow you to insert x86-64 assembly? ... No ...  
Surely the lowlevel `C/C++` will allow you to use `bswap`? ... No ...  
The modern software industry has turned it's back on high performance computing. According to them native assemblies
are dangerous.  
In modernity, security is prevalent above performance. "Write once, run anywhere" is the mantra. It cripples, however. 
Your PC is specific. Use these specifics to get the maximum performance!

### Ground has no memory manager
Ground has no garbage collector or reference count system. Objects are allocated on the stack and released when the 
scope is ended. For this reason, normal strings have a maximum of 255 characters. Larger literal strings can be assigned
to a `byte*` variable.
The code generated by Ground is reentrant, so multiple threads can run the same code if you use local variables. Recursion 
is also possible as can be seen in the sudoku.g example. See the `win32_chess.g` example on how to use additional threads.
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Chess.gif?raw=true" width="500" /><br/>
</p>

### GPU programming
High performance computing also includes the Graphics Processing Unit(GPU) with its many cores. Ground uses `raylib`
to compile and execute GPU shaders. For graphics effects that calculate every pixel on the screen, you best use GPU 
shaders. The CPU is fast enough to do the work, but the memory bus delay is the bottleneck. 
See the [snippet_circles](https://github.com/ReneOlsthoorn/Ground/blob/master/Examples/snippet_circles_sdl3.g) example, which
is an effect done with the CPU. For that example to run smoothly, I had to precalculate values and delegate the workload 
to 3 threads. That kind of plumbing code makes the simple effect hard to read.  
Now look at [gpu_circles](https://github.com/ReneOlsthoorn/Ground/blob/master/Examples/gpu_circles.g) example, which is the 
same effect but done with GLSL (OpenGL Shader Language). The code has no precalculation, is easier to read and executes 
faster.
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Circles.gif?raw=true" width="500" /><br/>
</p>

### Starting a new Ground program. Choosing a template
With the `#template` directive, the programmer can choose the template where the generated code is poured into.
The following templates are avaible:
* `#template console` This is the default and will open a console window.
* `#template sdl3` This will automatically include SDL3 assembly defines in the generated code. Specific template for SDL3.
* `#template raylib` Specific template for raylib. See `gpu_circles.g` for example.
* `#template retrovm` Template that works similarly to the C-64 VIC-II. It redraws the screen every frame and has several video modes. See `retrovm_smoothscroller.g` for example.
See the directory `Templates` for the sourcecode of the templates.

### Adding a library in Windows
With the `#library` directive, you can include a library. For instance `#library user32 user32.dll` does 3 things:
1. include user32.g into your sourcecode at that location.
2. insert the user32.dll into the loadtime DLL list of the template.
3. insert the user32_api.inc into the template.
Two libraries are automatically included: `msvcrt` and `kernel32`. They cannot be added again. For using them, you need to do `#include msvcrt.g` or `#include kernel32.g`
The following libraries can be seen in examples:
```
#library user32 user32.dll
#library comdlg32 comdlg32.dll
#library gdi32 gdi32.dll
#library ucrt ucrtbase.dll
#library glm libcglm-0.dll cglm

#library raylib raylib.dll raylib
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library sdl3_mixer SDL3_mixer.dll SDL3_mixer
#library box2d libbox2d.dll box2d
```
The second parameter is the Windows DLL name, third parameter is the Linux library name.

### Include a file
With the `#include` directive, you can insert a textfile into your sourcefile. This can be handy for splitting large sourcefiles. For
example see `bertus`, which is split into `bertus.g` and `bertus_helper.g`.  
When programming a `sdl3` or `raylib` program, you need to decide the screensize. So, you will often see:
```
#include graphics_defines1280x720.g
#include msvcrt.g
#include kernel32.g
```
That defines SCREEN_WIDTH and SCREEN_HEIGHT. When going to 960x560 screensize, you only need to change the include into `#include graphics_defines960x560.g`.

### Multiplatform C runtime library
On Windows there is msvcrt.dll, on Linux there is the clib runtime. Both libraries have simular functions. You can create a Ground
program that can run on both platforms. You will often see the following construction:
```
#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #include msvcrt.g
#windows #dllalias cruntime msvcrt
```
The lines starting with `#linux` will only run on linux, the lines starting with `#windows` only on Windows. This means that the 
dll alias `cruntime` will only point to clib on linux and will point to msvcrt on Windows.

### Hello, World and hardcoded functions
The smallest program is:
```
#template console
println("Hello, World");
```
See the function AddHardcodedFunctions() in the compiler for all the available hardcoded functions like println().

### Mixing of ground code and assembly
The danger of programming in higher level languages is that the control over the CPU is lost. Ground refuses that.
So, there are ways to mix the two. First of all, you can use the `asm { }` everywhere. The assembly code between the 
brackets will literally be used. Second, there is a special group, called g, which directly refers to an assembly 
variable. The advantage is that you stay in the ground language context.
So `g.SDL_WINDOWPOS_UNDEFINED` will resolve to the `SDL_WINDOWPOS_UNDEFINED` equate.
`g.[pixels_p]` will return the content of the `pixels_p` assembly variable.

A powerful mixing is this:
```
byte[61,36] screenArray = g.[screentext_p];
```
The content of the screentext_p assembly variable will be used by the array screenArray. You can also define an 
array `[]` at the right side of the equation and that will create a 61*36 sized array on the stack for you. 
After this initialization, the code can make statements like:
```
screenArray[30,10] = 'A';
```

Another piece to investigate is:
```
byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
if (*eventType == g.SDL_QUIT) { running = false; }
```
The first line allocated `SDL3_EVENT_SIZE`, that is 128, bytes. The second line creates a pointer of a u32 to an element. 
The third line retrieves the value that variable eventType points to and compares it with `SDL_QUIT`.  
In `smoothscroller.g`, you see a lot of examples of mixing ground and assembly.

### Variables
When creating an array, the memory will be reserved on the stack. For instance when you have `byte[40] array = [];`, 
array refers to the address of the array which will point to an array of 40 bytes. Defining a Class with variables will
align the variables at their natural alignment. So an 64-bit int defined after a byte will skip 7 bytes. This can be
prevented. Use `packed` after the Classes name for that. Array must have an element size of 1,2,4 or 8. Solve other 
element sizes with an array that contains pointers to bigger objects.  

### Only 64-bit
The `AMD Opteron` in 2003 was the first x86 processor to get 64-bit extensions. Although `AMD` was much smaller than 
`Intel`, they created the x86-64 standard. We are now 20+ years later and everybody has a 64 bit processor. Since 
`Windows 7`, which was released in 2009, the 64-bit version is pushed as the default. Nowadays, `Windows 11` only 
ships as 64-bit version, so 64-bit is a safe bet. That's why Ground will only generate x86-64 code.

### On Windows: Using ucrt or msvcrt
When you compile a C program with `Visual Studio 2026`, it links to `VCRUNTIME140.dll`, `VCRUNTIME140_1.dll` or whatever 
version of the VC runtime is active that week. It's a mess. Those DLLs are not available by default on a Windows system. 
So the users need to install the VC Runtime Redistributable, which is a hassle. The way to avoid this is simple: 
don't use the new VC runtimes, use the OG `msvcrt.dll` or the new `ucrtbase.dll`.  
The MSVCRT is available on all Windows versions since Windows XP. It is also a KnownDLL. See the registry at:
`Computer\HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\KnownDLLs`. MSYS2 advices to use `ucrt`, 
so that will be the future.

### Some remarks
* You can only declare Classes at the root level. Inner classes are not supported. Also using functions within functions are not recommended. It slows the code down.
* To clean up your code, methods and variables can be easily stored in a separate file that you include in the main sourcefile.
* During development of your shader, use the `console` template to be able to see the logging of the GLSL compiler. Also don't use fullscreen, because in the case your code crashes the desktop is not restored.
* At this moment, Ground does not support namespaces, so use a prefix in front of your classname when you reuse the class in different projects.
* Although float is a 64 bit datatype in Ground, 32 bit float literals can be described with an 'f' behind the value (like 0.0f). 0.0f32 would just look too confusing.

### Looking at the AST tree
When you do ```session.WriteAST = true;``` during compilation, an extra file is generated in the output which contains
the AST together with the generated code. This is handy for debugging purposes.

### On Windows: Debugging Ground code in x64dbg:
To reach a certain code location, you can use `asm{  nop}` in Ground to generate a nop instruction. In x64dbg, use ctrl-f 
an type `nop`. It will show you the location and double click the instruction to go to the location. 
Set the breakpoint there.  
On Linux, you can use `edb` as a debugger.

### Optimization
There is a simple AST optimizer (in `Optimizer.cs`), which will replace literals and removes unused variables. It will 
scan the AST node tree for usage of variables to avoid removing used variables.
```
int a = (2*5)+5+3+(4/2);
int b = 4*10;
int c = b / a;
```
Will result in the following generated code:
```
mov   rax, 2
```
The optimizer will fold the numbers of variable a and b and substitute the values in the calculation of c, which 
also results in a literal. The optimizer can also result in better readable code. For instance, look at the 
following function:
```
function NrMoves() : int {
	return ((movesListNeedle - movesList) / BYTES_PER_MOVE);
}
```
The BYTES_PER_MOVE is defined as 8, so you are tempted to do a `>> 3` in stead of a divide by 8. A shift right 
is faster than a divide operand. However, this is not needed because the optimizer does it for you.
After the node optimization, the code is emitted. Ground emits code as Linear Intermediate Representation (IR) 
objects and does peephole optimization with that.
Peephole optimization is like refactoring: it should always 100 percent work. For instance, when the emitted code is:
```
push  rax
pop   rcx
```
the peephole optimizer (in `CodeEmitter.cs`) will turn it into:
```
mov   rcx, rax
```
### Overview of the compilation process
These steps are done before the generated .EXE file is executed:

1) The Lexer generates Token objects from the sourcecode. Each token knows which category it belongs, so whether it is a keyword, operator or whatever.
2) The Parser takes the tokens and creates an Abstract Syntax Tree (AST). Now you have IfStatement, WhileStatement objects containing expressions or other statements.
3) The TypeChecker initializes the AST and creates symboltables. After that, the AST is evaluated which resolves specials like sizeof().
3) The Optimizer makes the AST more compact, for instance by combining integer or string literals.
4) The Compiler converts the AST to a list of x86-64 statements. Peephole optimization is done on that list.
5) The generated code is written on disk and the external assembler is started assemble it to an COFF file (on linux) or .EXE on Windows. On Linux, a link step is executed to generated an ELF executable.

### Tokenize details:
Each token can have multiple types. For instance, the "True" token has 3 types: Literal, Boolean and True. The tokens 
are delivered by the TokenDispenser object.

### Parsing and initialization of the tree:
Using the ParseStatement and ParseExpression methods will result in a AST the contains statements and expressions.
The parsing is done in two steps: first, the plain parsing is done. This is done in the Parser class. Second, the tree 
is Initialized, which puts variables, string and functions in the symboltable and also determines the correct expression
type of BinaryExpressions.  
For instance when the user adds a string and an integer, in the tree there be a BinaryExpression which holds the string 
as a Left-side expression and the integer as a Right-side expression. In the Initialize phase, the correct expression 
type will be determined, which is string in this case. This will not convert the Left-side and Right-side, but will only
determine the correct type in the parent node.  
At the moment of Compilation, in the Compiler.cs visitor loop, the Compiler will use this determined type to convert
the Left-side and Right-side using emitted code. In our example: the integer will get extra code which will convert the integer to a string (see usage of EmitConversionCompatibleType in method VisitorBinaryExpr in sourcefile Compiler.cs).

### ParentScopeVariable
When the Parser is done, we have a tree of Statement or Expression subclassed objects. The symbols in the symboltable
usually have a reference to these objects. So, what kind of symbol is ParentScopeVariable? Well, it defines a usage 
of a variable from another scope. So, the ParentScopeVariable knows how many levels down the original variable is. In
the code generation process this is important.

### Stack- and Heap allocation:
On Windows, the `stack` is 512k and is defined at the top of the generated assembly file. On Linux, the gcc linker determines the stack size.  
Normal variables and function parameters are allocated on the stack. This is also necessary because in multicore 
programming each process gets its own stack.  

### Emitting x86-64 code:
Code generation/emitting happens in the CodeEmitterX64 class. For different types, different codepaths are emitted. 
For instance in the method `CodeEmitterX64>>PopSub()` you see different code for different expression types. One for 
integer, one for float, one for strings.  
Why substract strings?  Well, that actually isn't the case. Normally the first part of a comparison is a substraction. When the result is zero, the values are equal. For comparing strings however, this substraction is skipped and a byte-for-byte string comparison is done.

### More details on code generation:
`RAX/XMM0` is used to transfer a value to read or write, so you can never rely on it to keep a value for long. There is a CPU class which allows you to reserve CPU register. This way you notice during compilation if a registers is double booked.  
Most functions start with `push rbp` followed by `mov rbp, rsp`. This makes the stack 16-byte aligned which is needed 
for the fastcall convention. This also means that the pointer for the parentframe is at `[rbp]`.

### The C++ problem
C++ is often used as a high-performance language. In the past, I used it often, but it always resulted in unreadable code. 
Good luck with C++'s `reinterpret_cast<Object>(-1)` or `std::shared_ptr<>`. Maybe you will also wonder, like me, why the 
copy-constructor is not called when the compiler is doing `Return value optimization`. You cannot rely on that behaviour 
however, because different compilers give different results.  
C++ is copy-by-value, which is different from C# and other modern languages. Suppose you have an array of XMSong objects:
`XMSong songs[]` and you want to change the name of the first entry.
```
XMSong song = songs[0];
song.name = "andere naam";
```
This works in C# but not in C++, because `song = songs[0]` will use the C++ copy-constructor to copy every field to the
new object. You can solve the problem in C++ by using pointers, but it will complicate the code.  
A fan of C++ is [OneLoneCoder](https://github.com/onelonecoder). In his olcUtil_Geometry2D.h, you see:
```
	// closest(l,p)
	// Returns closest point on line to point
	template<typename T1, typename T2>
	inline olc::v_2d<T1> closest(const line<T1>& l, const olc::v_2d<T2>& p)
	{		
		auto d = l.vector();
		double u = std::clamp(double(d.dot(p - l.start)) / d.mag2(), 0.0, 1.0);
		return l.start + u * d;
	}
```
I will not conform with this kind of code. The function is only 4 lines and already unreadable.  

### The annoyances of Visual Studio C
On Windows, many programmers use the 50 year old language C as their low-level programming language. Understandably so. 
The quality of the generated code is good and the sourcecode can be reused for other processors. 
However if you have chosen Visual Studio C, there are major annoyances:
1. The Visual Studio C compiler forces "secure" code onto you. Microsoft has `/GS`, `SDL checks` and runtime checks.
1. A massive runtime library is included when you create a `HelloWorld.exe`. Before you know it, you need to 
ship `vc_redist.x64.exe` with your little 4k demo.
1. Strange workarounds are needed when your try to "ignore all default libraries", such as `#define _NO_CRT_STDIO_INLINE` 
and `_fltused`. The default stacksize is 4k on a system with more than 8 Gb memory!
1. Visual Studio does not allow the mixing of C and assembly in the same function. The reason seems clear: manual 
inserted assembly makes optimization too hard for the compiler.

These annoyances make programmers look for alternatives. Many programmers nowadays use MSYS2, which is Unix look-a-like 
toolchain that offers C compilers like CLANG and GCC.  

C also shows its age. On x86, `int` and `float` are 2 bytes. On x86-32, they are 4 bytes. However, on x86-64 they still 
remain 4 bytes! That's confusing and not consistent.  
Ground tries to leave C behind and close the gap between compact highlevel constructs and assembly. Typical usage of 
x86-64 is in innerloops. See `.\Examples\mode7_optimized.g` for an example of innerloop optimization.  

### The C dereference pointer code problem
One specific problem, that I already discovered 30 years ago is the C pointer code problem. 
For instance, you have the following code:
```
Texture2D* tp = &texture;
tp->height = 100;
tp->format = 1;
tp->width = 100;
tp->mipmaps = 100;
```
After writing this code, you want to reuse it in a function which delivers the Texture2D parameter as a reference. 
Now you have a problem. You need to change all the `->` to `.`. It hits almost all of your code.  
The root problem is C demanding you to use `->` when it already knows the variable is a pointer. `Ground` will not put
you through this dereferencing of the pointer in every code line. It sees the variable is a pointer, so calling a 
property on it will automatically dereference.

### The neglected native Windows DLLs
The Portable Executable Format was introduced in Windows NT 3.1 in 1993. Along with it came the Windows DLL system as we
know it today. DLLs offer a separation between different modules and code bases. DLLs have a clear API that anyone can use. 
During loadtime, the OS loads all the dependencies of the executable.  
The WIN32 API was implemented. It was a building block that helped to make Windows the most dominant OS ever, reaching 
92% market share in the early 2000's.  
  
In hindsight, Microsoft forgot to add version numbers when loading DLLs. That let to the "DLL Hell", which Microsoft solved 
in Windows 98 with WinSxS and manifests. Unfortunately version numbering was never integrated in the PE format.  
  
In 1992, Microsoft released COM. After that DCOM and COM+. The focus went away from Native DLLs. In 1996 Microsoft worked 
on Visual J++. After the lawsuit with Sun Microsystems, Microsoft started the programming language C# and the managed code 
of DotNet. Microsoft even did a research project to create an OS using managed code, See 
project [Singularity](https://en.wikipedia.org/wiki/Singularity_%28operating_system%29).  
That project failed because it was too slow.  

After realising that managed code is too slow, you'd think that Microsoft would put effort into making a great library of 
high performance native Windows DLLs for common programming tasks. However, they didn't do that and the consequences are 
still felt today.

### Neglectance became failing
You want to load a JSON? Too bad, there is no native Microsoft Windows DLL available for that.  
You want to rotate 3D coordinates or play a music module? No native Microsoft Windows DLL for that.  
You want to load a JPG with a native Microsoft Windows DLL? Well, that will not be easy.  
You want to retrieve the contents of a webpage? There is ws2_32, but it takes a lot of code and is cumbersome. Better use
the opensource libcurl, a project which started small in 1997, but evolved to be very useful.  
  
This is not a coincidence. Like I said, Microsoft never tried to offer a great easy-to-use library of native DLLs in
Windows, although they had all the resources to do so. It probably is a conscious decision, because Microsoft sells 
software themselves and a great library in Windows would undermine their advantage.  
Nowadays, intiatives like MSYS2 puts Microsoft to shame by providing a list of precompiled packages that have links 
to documentation and sourcecode.  
If you want an open OS for programmers, it is better to move to Linux or BSD that contain standard libraries like 
libjpeg and libpng.  
  
The fact that so little functionality is offered by Windows DLLs has also consequences for `Ground`. Most of the 
DLLs must be downloaded, like SDL3 and libmikmod. Microsoft is a trillion dollar company with the most dominant OS 
for 30 years, but for loading a JPG I need a downloaded DLL... Windows is pretty much an empty shell.

### Looking for a high performance programming language with inline assembly.
Inserting assembly is a high performance feature. So, let's look at high performance languages. There are many 
to choose from these days. C#, Java, Smalltalk, Pharo and Python can be skipped because they are positioned as productivity languages with garbage collector.  
* `V language` : Transpiles to C and had no garbage collection. No focus on assembly in V.
* `Beef` : No garbage collector. C# look-a-like approach with it's own IDE. The backend is `LLVM`, so unfortunately no easy assembly.
* `Odin` : Also uses the LLVM backend. Odin positions itself as a general purpose language.
* `BlitzBasic` : supports inline assembly. But wait... it is 32 bit and the author is dead.
* `BlitzMax` : has an LLVM backend that does not support easy assembly language.
* `Wren` : is a scriping language.
* `Nim` : transpiles to C.
* `Goose` : transpiles to C.
* `Zen C` : offers inline assemby blocks, so that looks good. Is there a Windows version yet?
* `Dart` : has a garbage collector and is busy with flutter and has no focus on high performance.
* `Go` also has a garbage collector, but a small one. A high performance garbage collector can be faster than reference counting. Unfortunately Go does not support inline assembly. `Go` is a systems programming language and those languages want to abstract the CPU away.
* `Rust` : has a LLVM backend, so no easy assembly.
* `Zig` : LLVM backend.
* `Crystal` : LLVM backend. I coded a "Hello, World!". It was 660k and used VCRUNTIME140.dll, gc.dll and iconv-2.dll.
So, now you understand why `Ground` is necessary :-)  
There is only one CPU in your PC. Get a grip on it and let it dance!

### State of Ground : Alpha
The Ground language is `Alpha`, so do not use the language if you look for a stable language.
Ground is created to facilitate high performance code. Ground will always be Alpha!

### Write your own Programming Language!
The choices made in Ground might not be to your liking. Perhaps you want to use Go as the implementation language or 
support a different OS. Why not write your own language? Use the lexer from this compiler or borrow some code 
generation constructs. It might be less work than you think.  

### Ground is an Ode to the old x86-64 Windows PC
Ever since 1994, that is more than 30 years ago, I use the Microsoft DOS/Windows platform on x86 compatible machines.
I want to take a moment here to give credits to that platform.  
Recently, I took time to remember my old `Commodore 64` and `Amiga 500` days. Back then, I was heavily invested in the 
`Amiga 500`, because it seemed to be the successor of the `C-64`. However, the platform did not upgrade for a long time. 
The Amiga was released in 1985, but the next model for the masses was the `Amiga 1200` released at the end of 1992. 
That was more than 7 years later. I really felt let down by Commodore in 1990.  
  
Later it became clear that Commodore had no focus on the Amiga in the years 1988-1990. They were busy with the PC-line, 
like releasing the `PC-60-III`, the `CDTV` project and the `C-65` project. The C-65 had the new `CSG-4510` processor 
running at 3.5 Mhz, two `SID` chips, 128k of RAM, a `DMA` controller with `blitter` and new `VIC-III` chip displaying 
320x200 pixels and 256 colors.  
Meanwhile, Commodore totally neglected the `Amiga Ranger` prototypes created by Jay Miner in 1988.  
  
As a programmer, you invest a lot of time and effort in a platform and when it becomes inactive you feel lost. 
Fortunately, a clear winner was arising: The `Microsoft DOS/Windows` platform. `Microsoft Office 4.2` containing 
`MS-Word 6.0`, `MS-Excel 5.0` and `MS-Powerpoint 4.0` on 25 `1.44"` disks was a tremendous hit. Everyone wanted it.  
At the same time `DOOM 2` released, a tremendous hit for gamers. Again, everyone wanted it.  
The PC platform had cheap hardware, so everybody joined. This resulted in total MARKET DOMINATION.  
In 1994, I bought an `ESCOM 486DX2 66 MHz` PC with 420MB harddisk and 4MB memory. It was great. Now, 30 years and 
numerous PC's later, the platform is still alive. It has no vendor lock-in and you can pick and choose your moment 
to upgrade. We were truly blessed with this plaform and it's domination for the last 30 years. This must be said!  
However, it seems like the good times have ended!

### The Fall of Windows: turning away from the Personal Computer towards an agentic AI cloud OS
In 2026, several users were moving to Linux because Windows 11 collects personal data and sends it to the cloud. 
I'm referring to issues with Microsoft Edge, Copilot and Recall.  
You can use a third-party tool as such as [O&O ShutUp10++](https://www.oo-software.com/en/shutup10) to disable Copilot 
and Recall. However, with each new update, the settings can be turned on again. The whole situation is a shame, 
because Windows has such a great history. Users don't want to fight their OS.  
Microsoft plans to make Windows an agentic AI OS and forces users to give up anonymity with a required microsoft 
account login. This is done on purpose.  
Microsoft promotes subscription based computing. They have large investments in their 500+ datacenters. These 
datacenters must be paid for with Azure, AI or remote gaming subscriptions.  
Microsoft is pushing their services like Xbox Game Pass, Cloud storage Onedrive, AI Copilot, Microsoft Edge 
browser which transfers data to Microsoft and Ads in the start menu. It is simply irritating. Doesn't Microsoft 
know that Google became popular for not having ads in their startpage like Altavista?  
Microsoft also has keys to unlock your bitlocker. [They give them to the FBI.](https://www.forbes.com/sites/thomasbrewster/2026/01/22/microsoft-gave-fbi-keys-to-unlock-bitlocker-encrypted-data/)  

### The Fall of Windows: Smart App Control: No homebrew anymore.
Microsoft has a new feature in Windows 11 called Smart App Control. This is a gatekeeper for executables, 
preventing unrecognized programs from running. Apple already has this feature.  
Several services that I created myself would not run on Windows 11. After investigation, I noticed that the Smart
App Control prevented the services from running. Fortunately it could be deactived, but this is again a feature I don't 
want. Windows is moving its users away from the `Personal Computer` concept towards a subscription-based AI cloud computer usage. 
If we are not careful, in the future we will no longer own our own computing power and technology.  
Many users want freedom and are looking at Linux. Most definately the users that don't have the required TPM 2.0 
that Windows 11 requires will be looking for a new OS.

### My move to Linux / Manjaro
If you read this document, you'll notice that I'm grateful for the past of Windows, but was highly frustrated by the state 
in 2026. As a result, in July 2026 I gave Linux a try and that exceeded my expectations. At this moment I use Manjaro, a stable 
OS that is able to run Steam. It is derived from Arch which offers rolling releases.  
Linux also has problems. There are 450+ active linux distros. So, creating an executable for `Linux` cannot be done. It would 
not work on most Linux distros.

### Support for NASM
A thing to note is that `NASM` cannot force the use of a specific function in a specific shared library. On Linux, when a dynamically 
linked program runs, the dynamic linker (ld.so) resolves function symbols in a specific order. Once it finds the first definition 
of a function, it stops looking and binds the call to that implementation. With the LD_PRELOAD functionality, you can put your 
library first, so you can override all functions in a program. Handy for debugging, bad for security.  
In linux, a functionname is just a string and to avoid several functions having the same name and therefore becoming unreachable, 
every C library chooses a prefix in all functionnames.  
On Windows, we want to specifically call a function on a specific DLL. Therefore Ground calls a function in the format of `DLL@Function`.
Next, the COFF object file is modified so the function is turned into `DLL:Function` and that format is understood by `GoLink` to 
automatically be linked. So, no need for `LIB` files. Also you don't need large API definition lists in Ground anymore.  
Downside of this is that while linking you need a library that has the same name as the library in Ground. For instance, having a library
in Ground called xmp will need a xmp.dll in the compilation directory. However, the GoLink linker will use the original DLL name 
when generating the .EXE, so during runtime the libxmp.dll must be available. In `LoadResourcesWindows.bat` there is a part dedicated to 
copying several DLLs for this requirement. I hope to solve these problems in the future.  

### Future direction of Ground
Raylib can play .xm module music, play samples at a certain pitch and has support for shaders. SDL3 is also a good library, but
has less features out of the box. So raylib will be the default game programming library, Linux will be the default OS and NASM
the default assembler.

### General Expert Programming Advise
Local executables are pushed out, because A.I. can reverse engineer them and companies do not want that.  
So, HTML, CSS, Javascript & Typescript, WebAssemblies and WebGL seems to be the future.  
A.I. will dominate programming and when it creates high performance code it will generate C/C++ or assembly itself. I see no 
room for `Ground` in that scenario.

### Corridor Shooter
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Corridor_Shooter.jpg?raw=true" width="500" /><br/>
Keep alive!</p>

### The Bertus game
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Bertus.gif?raw=true" width="491" /><br/>
Try to beat the 4 levels!</p>

### Pinball
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Pinball.jpg?raw=true" height="500" /><br/>
To bump the machine, press [Space].</p>

### Racer
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Racer.gif?raw=true" width="500" /><br/>
Motor racing game. Avoid the other motor racers.</p>

### Jump
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Jump.gif?raw=true" width="500" /><br/>
Jump on the platforms. 3D starfield background.</p>

### RetroVM: Smoothscroller
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Smoothscroller.jpg?raw=true" width="500" /><br/>
Scrolling is always good. Bouncing objects done with the Box2d Physics engine. Done with the retrovm template.</p>

### Game Of Life
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_GameOfLife.gif?raw=true" width="500" /><br/>
Watch the Game Of Life patterns blow up! The current version has 20 different patterns.</p>

### The Fire example using only CPU
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Fire.gif?raw=true" width="500" /><br/>
The retro PC demo effect.</p>

### Classic Snake game
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Snake.gif?raw=true" width="498" /><br/>
Feed the snake 100 meals.</p>

### The Plasma example with no colorcycling on CPU
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_plasma_non_colorcycling.gif?raw=true" width="500" /><br/>
Smoother than an Amiga 500 Copper plasma.</p>

### Tetrus
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Tetrus.gif?raw=true" width="500" /><br/>
Solve 30 lines to complete.</p>

### Mode 7 using CPU
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Mode7.png?raw=true" width="500" /><br/>
125 codelines that visually prove that depth is a division.
</p>

### Bugs
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Bugs.gif?raw=true" width="500" /><br/>
Let the bugs eat eachother and don't let any escape!</p>

### Connect 4
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Connect4.jpg?raw=true" width="500" /><br/>
Play Connect 4.</p>

### Play Chess against StockFish
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Chess.gif?raw=true" width="500" /><br/>
Play Chess locally against StockFish!<br/>
Set it to ELO 1 in the sourcecode or prepare to be beaten.</p>

### High Noon shootout
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_High_Noon.gif?raw=true" width="500" /><br/>
A proper shootout at High Noon in Videopac G7000 retro style.</p>

### Memory
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Memory.gif?raw=true" width="400" /><br/>
Can you beat 7 levels of classic memory?</p>

### Fireworks using CPU
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Fireworks.gif?raw=true" width="500" /><br/>
How can a Firework show promote x86-64 assembly?</p>

### Amiga balls and Tracker
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_3D.gif?raw=true" width="500" /><br/>
Rotating Balls object. Matrix calculations done with CGLM.</p>

### Amiga Electronic Life 2026
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Electronic_Life.gif?raw=true" width="500" /><br/>
Electronic Life is back after 36 years!</p>

<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Amiga_Electronic_Life.gif?raw=true" width="350" /><br/>
This was the original "Electronic Life" from 1990 on the Amiga</p>

### Circles
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Circles.gif?raw=true" width="500" /><br/>
Circles demo effect. CPU and GPU versions of the effect are available.</p>

### Spiral
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Spiral.gif?raw=true" width="500" /><br/>
Spiral demo effect</p>

### Hexacubes
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Hexacubes.gif?raw=true" width="500" /><br/>
Hexacubes effect</p>

### Quasi Infinite Zoom Voronoi
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Zoom.jpg?raw=true" width="500" /><br/>
GLSL: Quasi Infinite Zoom Voronoi</p>

### Starfall
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Starfall.jpg?raw=true" width="500" /><br/>
GLSL: Starfall</p>

### Fireball
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Fireball.jpg?raw=true" width="500" /><br/>
GLSL: Fireball</p>

### Under water
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Onderwater.jpg?raw=true" width="500" /><br/>
GLSL: Under water</p>

### Rubber Cube
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_Rubber_Cube.jpg?raw=true" width="500" /><br/>
GLSL: Rubber Cube</p>

### Tempo Typen
<p align="center">
<img src="https://github.com/ReneOlsthoorn/Ground/blob/master/Misc/Ground_TempoTypen.gif?raw=true" width="500" /><br/>
Tempo Typen</p>

### Changelog
2025.01: `Kotlin` look-a-like for-loops.  
2025.04: Bertus game.  
2025.06: Snake game. Game Of Life.  
2025.07: Tetrus game.  
2025.08: Racer game.  
2025.09: Jump game, Bugs game, ConnectFour (Vier-op-een-rij) and Chess using `StockFish` added.  
2025.10: High Noon game.  
2025.11: Memory game.  
2025.12: Fireworks demo. Amiga Balls demo.  
2026.01: Electronic Life 2026.  
2026.02: Circles effect, Spiral effect and Hexacubes effect added.  
2026.04: Reference counting memorymanager removed. `Raylib 6.0` template added.  
2026.05: Several `GLSL` examples added. f32 literals added.  
2026.06: Support for nested properties and automatic dereferencing of pointer related code. Tempotypen game added.  
2026.08: Support for `Linux` added. Started implementation of the `System V AMD64 ABI`.  
2026.09: Problems with Soloud(crashes) and Mikmod(very slow) on Linux. Now using SDL3_mixer for playing a mod. Some examples made working for Linux (`Manjaro` in my case).  
2026.10: Continued to work on the `System V AMD64 ABI`. Move to `NASM` for Linux. Removed Soloud.  
2026.11: Upgraded Windows assembler to `FASM 2`. Refactored FunctionCall. New keyword: `volatile`. Use it to prevent the optimizer from removing your variable.  
2026.12: A.I. has landed on the Ground.  
2026.12: Peephole optimizations added. The results are great! Replaced Chipmunk with Box2d due to a freeze issue with the MSYS2 and Linux Chipmunk DLLs.  
2026.12: Many examples converted to raylib with it. Now using Libxmp to get the mod pattern position.  
2026.12: Pinball added. Moved to `NASM` on Windows. Included GoLink, a free linker which does not need `.lib` files, but looks in the DLLs for the functions to link.  
2026.12: Corridor Shooter added.  
