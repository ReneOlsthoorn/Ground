# The Ground Programming Language: a manual

Dec 24, 2026

Ground is a small, C-like language that compiles straight to x86-64 machine code for Windows and Linux. It is built for programs that draw and move things: games, demos and pixel effects. It also lets you drop down to assembly whenever you want.

This manual assumes you have programmed a little before. Every complete example was compiled and run on Linux with the compiler source as it stood on the date above, and the output shown is what they printed. Windows-specific notes come from reading the compiler source and were not run.

## 1. Getting started

### What you need

|  | Linux | Windows |
| --- | --- | --- |
| Build the compiler | .NET SDK (the project targets .NET 11) | .NET SDK (the project targets .NET 11) |
| Assembler | `nasm` on the path | `fasm2\fasm2.cmd` in the folder you compile from |
| Linker | `gcc` | none, the assembler writes the .exe |
| Graphics programs | SDL3 or raylib installed | `sdl3.dll` or `raylib.dll` next to the .exe |

### Build the compiler

Run this in the folder that holds `GroundCompiler.csproj`:

```bash
dotnet build -c Release -p:SolutionDir=$PWD/
cd bin/Release
```

The compiler looks for its `Templates` and `Include` folders in the current directory, so compile from `bin/Release`, where the build puts copies of both. With an older SDK, change `TargetFramework` in the project file first. This manual was tested with .NET 10 that way.

### Hello, world

Save this as `hello.g` in `bin/Release`:

```c
#template console
println("hello, world");
```

Compile and run it on Linux:

```bash
./GroundCompiler hello.g
./hello
```

On Windows the commands are `GroundCompiler hello.g` and `hello.exe`.

There is no `main` function. Statements run from the top of the file to the bottom, and `return;` at the top level ends the program.

The compiler looks for your file in the current folder, then in `GroundCode`, then in `Examples`. It leaves the generated `hello.asm` next to the program, which is worth reading when you are curious.

### When something goes wrong

Compile errors name the problem and usually the line:

```text
ERROR:
Undeclared variable a.
line 1 in hello
```

The compiler exits with code 0 even after an error, so a build script must check the output and not the exit code.

### A first real program

```c
// Guess the number
int secret = 7;
int tries = 0;
int guess = 0;

while (guess != secret) {
    print("Your guess (1-10): ");
    guess = gc.input_int();
    tries++;
    if (guess < secret)
        println("Too low");
    else if (guess > secret)
        println("Too high");
}
println("Correct! Tries: " + tries);
```

`print` writes text, and `println` writes text plus a line end. `gc` is a built-in group of helper functions, listed in chapter 12.

## 2. Variables and types

Declare a variable with its type, a name and usually a starting value. Every statement ends with a semicolon.

```c
int lives = 3;
float speed = 2.5;
bool alive = true;
string name = "Bertus";
byte letter = 'A';

lives = lives - 1;
println(name + " has " + lives + " lives");
println(speed);
println(alive);
println(letter);
```

```text
Bertus has 2 lives
2.5000000000
true
65
```

A character in single quotes is a number, its character code, so `letter` prints as 65.

| Type | Size | Holds |
| --- | --- | --- |
| `int`, `integer`, `i64` | 8 bytes | Signed whole number |
| `i32`, `i16`, `i8` | 4, 2, 1 bytes | Smaller signed whole numbers (see the note below) |
| `u64`, `u32`, `u16`, `u8`, `byte` | 8, 4, 2, 1, 1 bytes | Unsigned whole numbers |
| `float`, `double`, `f64` | 8 bytes | Decimal number |
| `f32` | 4 bytes | Decimal number, used by graphics libraries |
| `bool`, `boolean` | 1 byte | `true` or `false` |
| `string` | 256 bytes | Text of up to 255 bytes |
| `ptr`, `pointer` | 8 bytes | A memory address |

Use `int` and `float` for your own calculations. The smaller types are for pixels, large arrays, and structures you share with a library.

> **Small types wrap around.** An `i8` holds -128 to 127, an `i16` holds -32768 to 32767, and an `i32` about 2.1 billion either way. A value outside that range wraps: after `i8 small = 127; small = small + 1;`, `small` is -128.

### Writing numbers

| Form | Example | Value |
| --- | --- | --- |
| Decimal | `255` | 255 |
| Hexadecimal | `0xff` or `$ff` | 255 |
| Binary | `0b101` | 5 |
| Binary, drawn | `0b.X.X` | 5 (a dot is 0, an X is 1) |
| Decimal fraction | `1.25` | `float` |
| Small fraction | `1.25f` | `f32` |

### Conversions

Ground converts between whole numbers and fractions when you assign one to the other. Going from `float` to `int` rounds to the nearest whole number, and it does not cut off the fraction. An exact half goes to the even neighbour: 2.5 becomes 2 and 3.5 becomes 4.

```c
float f = 2.7;
int n = f;
println(n);
println(7 / 2);
println(7.0 / 2);
```

```text
3
3
3.5000000000
```

Dividing two whole numbers gives a whole number. Make one side a fraction to get a fraction.

### Names and scope

- Keywords and built-in type names ignore upper and lower case. Your own names, and built-in functions such as `println`, do not.
- A block between `{` and `}` does not create a new scope. A variable declared inside an `if` or a loop still exists after it, and declaring the same name twice in one function is an error.
- Give every local variable a value. Without one it can contain leftover memory.
- Do not name a variable `g`. That name is reserved for reaching assembly symbols (chapter 11).
- Add `volatile` before the type when assembly code or another thread changes the variable, so the optimizer leaves it alone.

## 3. Operators

This table runs from the operators applied last to the ones applied first. When in doubt, use parentheses.

| Order | Operators | Meaning |
| --- | --- | --- |
| 1 (last) | `or` `\|\|` | Or |
| 2 | `..` `..<` | Range in a `for` loop |
| 3 | `and` `&&` | And |
| 4 | `==` `!=` | Equal, not equal |
| 5 | `<` `<=` `>` `>=` | Compare |
| 6 | `<<` `>>` | Shift bits |
| 7 | `+` `-` | Add, subtract, join text |
| 8 | `\|` | Bitwise or |
| 9 | `&` | Bitwise and |
| 10 | `^` | Bitwise exclusive or |
| 11 | `*` `/` `%` | Multiply, divide, remainder (whole numbers only for `%`) |
| 12 | `not` `!` `-` `&` `*` | Not, negative, address of, value at |
| 13 (first) | `x++` `x--` | Add or subtract one, after the value is used |

Three of these differ from C:

- **`and` and `or` always evaluate both sides.** In `if (p != null and p.x > 0)` the second half runs even when `p` is null. Use two nested `if` statements for that.
- **`and` and `or` work on bits.** `12 and 3` is 0, which counts as false. Compare first: `if (a != 0 and b != 0)`.
- **`|`, `&` and `^` bind tighter than `+`.** `2 + 3 & 1` means `2 + (3 & 1)`.

`+=`, `-=` and `++x` are not supported. Write `x = x + 2;` or `x++;`. The `++` form works on variables and class fields, but not on array elements: write `a[0] = a[0] + 1;`.

## 4. Decisions and loops

### if and else

```c
int score = 65;
if (score >= 80)
    println("great");
else if (score >= 50)
    println("passed");
else
    println("try again");

if not (score == 100)
    println("not perfect");
```

```text
passed
not perfect
```

Braces are optional around a single statement.

### for with a range

This is the usual loop. The loop variable needs no declaration.

```c
for (i in 1..5)
    print(i + " ");
println("");

for (i in 0..<5)
    print(i + " ");
println("");

for (i in 3..1)
    print(i + " ");
println("");
```

```text
1 2 3 4 5 
0 1 2 3 4 
3 2 1 
```

`..` includes the last number and `..<` stops before it, which suits arrays. A range counts down only when both ends are fixed numbers. With a variable, as in `for (i in n..1)`, it always counts up.

### for as in C

```c
for (int i = 10; i > 0; i = i - 3)
    print(i + " ");
println("");
```

```text
10 7 4 1 
```

The `int i` here is a normal declaration, so a second loop with `int i` in the same function is an error. Range loops can reuse a name freely.

### while, break and continue

```c
int n = 1;
while (true) {
    n = n * 2;
    if (n > 50)
        break;
}
println(n);

for (i in 1..6) {
    if (i % 2 == 0)
        continue;
    print(i + " ");
}
println("");
```

```text
64
1 3 5 
```

`break` and `continue` work in every loop. In a `while` loop, `continue` goes straight back to the condition, so change the loop variable before it. In a `for` loop, the step still runs.

## 5. Text

Join text with `+`. Numbers and booleans become text automatically.

```c
int seconds = 3;
string line = "Time: " + seconds + "s";
println(line);
println("Sum: " + 1 + 2);
println("Sum: " + (1 + 2));

if (line == "Time: 3s")
    println("equal");
println(gc.strlen(line));
```

```text
Time: 3s
Sum: 12
Sum: 3
equal
8
```

- A string holds at most 255 bytes. Anything longer is cut off without a warning when you join text.
- `==` and `!=` compare the text. `<` and `>` compare memory addresses, so do not use them for sorting.
- Assigning a string copies it.
- `s[0]` is the first byte as a number. You can also write to it: `s[0] = 'J';`.

### Special characters

| Write | To get |
| --- | --- |
| `\n` | New line |
| `\r` | Carriage return |
| `\09` | Tab |
| `\22` | Double quote |
| `\` and two hexadecimal digits | The byte with that value |

Other C escapes such as `\t` and `\"` are not recognised. Any backslash followed by two hexadecimal digits is converted, including by accident: `"\be"` becomes one byte.

Text between backquotes can span several lines and contain double quotes. The raylib examples store shader code this way.

### Characters and hexadecimal

`chr$` turns a code into text, and `gc.hex$` turns a number into hexadecimal with a given number of digits.

```c
string word = "abc";
for (i in 0..<gc.strlen(word)) {
    string one = chr$(word[i]);
    print(one + "-");
}
println("");

string colour = gc.hex$(255, 4);
println(colour);
```

```text
a-b-c-
00ff
```

Store the result of `chr$` or `gc.hex$` in a string variable before you use it. The text they return is temporary: `println(chr$(65))` prints garbage, and so does joining two `chr$` calls in one expression.

## 6. Functions

```c
function add(int a, int b) : int {
    return a + b;
}

function greet(string who) {
    println("Hi " + who);
}

println(add(2, 3));
greet("Rene");
```

```text
5
Hi Rene
```

Write the result type after a colon. Without one, the result is treated as an `int`, so a function that returns a `float`, a `string` or a `bool` needs its type. A parameter without a type is also an `int`.

Pass exactly as many values as the function has parameters. The compiler does not report a mismatch properly: too many crashes it, and too few leaves garbage in the missing ones.

### Declare before use

A function must appear in the file before the code that calls it. When two functions call each other, or you want the details further down, announce the function first by ending it with a semicolon:

```c
function finish();

function start() {
    println("start");
    finish();
}

function finish() {
    println("finish");
}

start();
```

```text
start
finish
```

An announced function that never gets a body is allowed. Calls to it do nothing. Chapter 10 uses this for optional hooks.

### Global variables

Functions can read and change variables declared at the top level. Functions can also be nested, and the inner one sees the outer one’s variables.

```c
int score = 0;

function addScore(int points) {
    score = score + points;
}

addScore(10);
addScore(5);
println(score);
```

```text
15
```

A parameter can have the same name as a global variable. Inside that function, the name means the parameter. With `int size = 10;` at the top, `function f(int size) { println(size); }` prints 5 for `f(5)`.

### What a function can change

Numbers, booleans and strings are passed as copies. Arrays and class instances are passed by reference, so changes reach the caller. To change a caller’s number, pass its address (chapter 9).

A function cannot safely return an array or class instance that it created, because that memory is released when the function ends. Let the caller create it and pass it in.

### Groups

A group puts functions under a shared name, to avoid clashes:

```c
group tools {
    function twice(int n) : int { return n * 2; }
    function four(int n) : int { return twice(twice(n)); }
}
println(tools.four(3));
```

```text
12
```

## 7. Arrays

```c
int[] scores = [90, 75, 82];
scores[1] = 80;
println(scores[1]);
println(countof(scores));

int[3,2] map = [
    1, 2, 3,
    4, 5, 6 ];
println(map[2,1]);
```

```text
80
3
6
```

Indexes start at 0. In a two-dimensional array the first number is the column (x) and the second is the row (y), so `int[3,2]` is 3 wide and 2 high. Nothing checks that an index is in range.

`countof(a)` gives the number of elements and `sizeof(a)` the number of bytes. Both are worked out while compiling, so inside a function they do not work on an array parameter. Pass the length along:

```c
function total(int[] values, int count) : int {
    int sum = 0;
    for (i in 0..<count)
        sum = sum + values[i];
    return sum;
}

int[] scores = [90, 75, 82];
println(total(scores, countof(scores)));
```

```text
247
```

### Three ways to create an array

| Form | Memory | Starts as |
| --- | --- | --- |
| `int[100] a = [];` | The stack of the current function | Leftover memory, so fill it first |
| `int[100] a = [] asm;` | Part of the program itself | All zeros |
| `int[100] a = null;` | None yet | Point it at memory later |

Use the `asm` form for large tables. On Windows a program’s whole stack is 512 KB. The `asm` form also takes a list of fixed values: `int[] jump = [-6, -4, -2, 0] asm;`.

Array assignment does not copy. After `int[2] b = a;`, both names refer to the same elements.

Two limits to know:

- A list cannot mix `1` and `1.5`. Write `[1.0, 1.5]`. For an `f32` array, write `[1.0f, 1.5f]` or add `asm`.
- You can read elements of a `string` array, but assigning a new string to an element does not compile.

## 8. Classes

A class groups fields and the functions that work on them. Inside those functions, reach every field and function through `this`.

```c
class Enemy {
    string name;
    int hp;

    function hit(int damage) {
        this.hp = this.hp - damage;
    }
    function isAlive() : bool {
        return this.hp > 0;
    }
}

Enemy bug;
bug.name = "Bug";
bug.hp = 10;
bug.hit(4);
println(bug.name + ": " + bug.hp);
bug.hit(6);
println(bug.isAlive());
```

```text
Bug: 6
false
```

`Enemy bug;` creates the instance immediately. Its fields hold leftover memory until you set them.

You can also fill all fields at once, in the order they are declared. Give a value for every field:

```c
class Point {
    float x;
    float y;
    function length() : float {
        return gc.sqrt(this.x * this.x + this.y * this.y);
    }
}
Point p = Point(3.0, 4.0);
println(p.length());
```

```text
5.0000000000
```

### Arrays of instances

```c
class Star {
    int x;
    int speed;
}
Star[3] stars = [];
for (i in 0..<3) {
    stars[i].x = i * 100;
    stars[i].speed = i + 1;
}
stars[2].x++;
println(stars[2].x);
```

```text
201
```

### Rules

- Declare classes at the top level, not inside a function.
- Assigning one instance to another does not copy it. Both names then refer to the same data.
- Set array elements field by field. `stars[0] = Star(1, 2);` does not compile.
- There is no inheritance and there are no custom constructors. Use a function such as `init`.
- A field can be another class, as in `line.start.x`.
- An array field such as `int[4] slots;` is accepted, but `s.slots[2] = 5;` crashes. Use a pointer: `int* slots = &s.slots;` and then `slots[2] = 5;`.

### Memory layout

Fields are aligned the way a C compiler does it, so a class can describe a C structure. Three words after the class name change this:

| Declaration | Effect |
| --- | --- |
| `class Header packed { … }` | No padding between fields, for file formats |
| `class Event size 128 { … }` | Forces the total size in bytes |
| `class Vec2 struct { … }` | Passed to a library by value when it fits in a register |

## 9. Pointers and memory

A pointer holds the address of something. `&x` takes an address and `*p` reads or writes what it points to.

```c
function swap(int* a, int* b) {
    int keep = *a;
    *a = *b;
    *b = keep;
}
int m = 1;
int n = 2;
swap(&m, &n);
println(m + " " + n);

int[3] v = [10, 20, 30];
int* p = &v[0];
println(p[1]);
println(*(p + 8));
```

```text
2 1
20
20
```

`p[1]` steps by whole elements. `p + 8` steps by **bytes**, unlike C.

`ptr` is an address without a type. Assign it to a typed pointer to use what it points to:

```c
#include clib.g

class Point { int x; int y; }

Point* spot = clib.malloc(sizeof(Point));
spot.x = 8;
*spot.y = 9;
println(spot.x + spot.y);
clib.free(spot);
```

```text
17
```

Both `spot.x` and `*spot.x` reach a field through a pointer. The bundled examples use the second form.

There is no garbage collector. Memory from `malloc` stays in use until you call `free`. Everything else disappears when its function ends.

## 10. Graphics

The `#template` line chooses the kind of program:

| Template | Use it for | Platforms |
| --- | --- | --- |
| `console` (the default) | Text programs | Windows, Linux |
| `sdl3` | Pixels, sprites, sound and input through SDL3 | Windows, Linux |
| `raylib` | Shapes, textures and GPU shaders through raylib | Windows, Linux |
| `retrovm` | A text-and-tiles retro screen | Windows |

### Draw pixels

The quickest way to a window is `pixelwindow.g`. It opens a 1280 × 720 window, runs the main loop and closes when you press Escape. You fill in the functions it calls:

| Function | Called |
| --- | --- |
| `Init()` | Once, before the loop |
| `Update()` | Every frame |
| `DeInit()` | Once, after the loop |

All three are optional. This draws a moving gradient:

```c
string pixelWindowTitle = "Gradient";
#include pixelwindow.g

function Update() {
    for (y in 0..<SCREEN_HEIGHT) {
        for (x in 0..<SCREEN_WIDTH) {
            int red = (x + frameCount) & 0xff;
            int blue = y & 0xff;
            pixels[x, y] = 0xff000000 + (red << 16) + blue;
        }
    }
}
```

A pixel is `0xAARRGGBB`: opacity, red, green, blue. `frameCount` is provided by the include. It needs SDL3 and SDL3\_image to be installed, even if you load no images.

> **Declare your variables above the `#include pixelwindow.g` line.** The main loop is inside that file, so a statement below the include runs only after the window closes. A variable given its value there still holds garbage while your `Update` runs.

### Move something with the keyboard

```c
string pixelWindowTitle = "Move the square";
int playerX = 600;
int playerY = 320;
#include pixelwindow.g

function DrawSquare(int left, int top, u32 color) {
    for (y in 0..<64)
        for (x in 0..<64)
            pixels[left + x, top + y] = color;
}

function Update() {
    u8* keys = sdl3.SDL_GetKeyboardState(null);
    if (keys[g.SDL_SCANCODE_LEFT] and playerX > 0)
        playerX = playerX - 4;
    if (keys[g.SDL_SCANCODE_RIGHT] and playerX < SCREEN_WIDTH - 64)
        playerX = playerX + 4;
    if (keys[g.SDL_SCANCODE_UP] and playerY > 0)
        playerY = playerY - 4;
    if (keys[g.SDL_SCANCODE_DOWN] and playerY < SCREEN_HEIGHT - 64)
        playerY = playerY + 4;

    gc.fill32(pixels, SCREEN_WIDTH * SCREEN_HEIGHT, 0xff202040);
    DrawSquare(playerX, playerY, 0xffffcc00);
}
```

SDL functions start with `sdl3.` and SDL constants with `g.`. For sprites, sound effects and full games, read `snake.g`, `bugs.g` and `bertus.g` in the examples.

### raylib

With raylib you write the main loop yourself:

```c
#template raylib
#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

class Ball {
    float x;
    float y;
    float speedX;
    float speedY;

    function Move() {
        this.x = this.x + this.speedX;
        this.y = this.y + this.speedY;
        if (this.x < 40.0 or this.x > SCREEN_WIDTH_F - 40.0)
            this.speedX = 0.0 - this.speedX;
        if (this.y < 40.0 or this.y > SCREEN_HEIGHT_F - 40.0)
            this.speedY = 0.0 - this.speedY;
    }

    function Draw() {
        raylib.DrawRectangle(this.x - 40, this.y - 40, 80, 80, 0xff00a5ff);
    }
}

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Bouncing box");
raylib.SetTargetFPS(60);

Ball ball = Ball(200.0, 150.0, 6.0, 4.0);

while (!raylib.WindowShouldClose()) {
    ball.Move();
    raylib.BeginDrawing();
    raylib.ClearBackground(COLOR_BLACK);
    ball.Draw();
    raylib.EndDrawing();
}
raylib.CloseWindow();
```

raylib colours are `0xAABBGGRR`, with red and blue swapped compared with SDL. The colour above is orange. For GPU effects, start from `raylib_intro.g`, which passes shader code in a backquoted string.

## 11. Files, libraries and assembly

### Directives

Lines that start with `#` are handled while the source is being read.

| Directive | Effect |
| --- | --- |
| `#template name` | Chooses the kind of program |
| `#include file.g` | Reads another Ground file at this point |
| `#define NAME 16` | Gives a fixed value a name |
| `#library name file.dll linuxname` | Links a library and includes `name.g` |
| `#dllalias newname oldname` | Gives a library’s functions a second name |
| `#windows …` / `#linux …` | Uses the rest of the line on that system only |

`#include` looks in `Include`, then the current folder, then `GroundCode` and `Examples`.

`#define` accepts one number or string, or whole numbers combined with `+` and `*`. These are worked out from left to right, so `2 + 3 * 4` gives 20. Negative numbers and `true` or `false` do not work.

```c
#define TILE 16
#define COLUMNS 20
#define MAP_WIDTH TILE * COLUMNS
println(MAP_WIDTH);

if (gc.linux)
    println("running on Linux");
if (gc.windows)
    println("running on Windows");
```

```text
320
running on Linux
```

The usual way to use the C library on both systems:

```c
#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #include msvcrt.g
#windows #dllalias cruntime msvcrt

println(cruntime.cos(0.0));
```

```text
1.0000000000
```

### Libraries in the Include folder

| File | Gives you |
| --- | --- |
| `sdl3.g`, `sdl3_image.g`, `sdl3_mixer.g` | Windows, drawing, input, images, sound |
| `raylib.g` | raylib drawing, shaders and audio |
| `box2d.g`, `chipmunk.g` | 2D physics |
| `glm.g` | 3D matrix and vector maths |
| `soundtracker.g`, `mikmod.g` | MOD music |
| `clib.g` (Linux), `msvcrt.g` and `ucrt.g` (Windows) | C library functions |
| `libcurl.g` | Downloads |
| `kernel32.g`, `user32.g`, `gdi32.g`, `comdlg32.g` | Windows system functions |
| `utils.g` | Random numbers, angles, circle test |

Open the `.g` file to see which functions it declares. Only those can be called.

### Call a C function yourself

Declare it with `dll`, the library’s name and its parameters. On Linux the assembler must also know the symbol, which takes an `extern` line:

```c
#include clib.g
asm procedures {
extern strtol
}
dll clib function strtol(string text, ptr end, i32 base) : int;

println(clib.strtol("123", null, 10));
```

```text
123
```

The `extern` form is NASM syntax, so it is for Linux. On Windows, the function goes in the library’s `_api.inc` file in `Include`. Match C types by size: a C `int` is `i32`, a C `float` is `f32` and a C `double` is `float`.

### Threads

A thread runs a function that has no parameters, next to the rest of the program. It can use global variables.

```c
volatile bool busy = true;
int answer = 0;

function Worker() {
    answer = 6 * 7;
    busy = false;
}

#windows GC_CreateThread(Worker);
#linux   GC_Clone(Worker);

while (busy) { }
println(answer);
```

```text
42
```

### Inline assembly

Inside `asm { }`, a variable is `[name@function]`. At the top level the function is `main`.

```c
function double_it(int n) : int {
    asm {
        mov rax, [n@double_it]
        add rax, rax
        mov [n@double_it], rax
    }
    return n;
}
println(double_it(21));

asm data {
counter dq 7
}
g.[counter] = g.[counter] + 1;
println(g.[counter]);
```

```text
42
8
```

- `g.[counter]` is the value stored at an assembly label. `g.counter` is the label’s address, or the value of a constant.
- `asm data`, `asm procedures`, `asm main` and `asm equates` put the code in that part of the program.
- `function name(int n) asm { … }` makes the whole function assembly. Leave the result in `rax`.
- You may change `rax`, `rcx`, `rdx` and `r8` to `r11` freely. Restore any other register you use.
- Linux programs are assembled by NASM and Windows programs by FASM. Stick to what both accept: `push rdi rdx` on one line works in FASM only.

## 12. Built-in functions

These are always available, without an include.

| Function | Result |
| --- | --- |
| `print(text)`, `println(text)` | Writes text, without or with a line end |
| `assert(condition)` | Stops the program with an error message when the condition is false |
| `chr$(code)` | One-character text |
| `sizeof(x)` | Size in bytes of a variable, class or number type |
| `countof(array)` | Number of elements |
| `zero(x)`, `zero(array, bytes)` | Fills a class instance, or that many bytes of an array, with zeros |
| `gc.input_int()` | A whole number typed by the user, zero or higher (on Linux, a negative one reads as a large positive number) |
| `gc.input_string()` | One word typed by the user |
| `gc.strlen(text)` | Length in bytes |
| `gc.hex$(value, digits)` | Hexadecimal text |
| `gc.abs(n)`, `gc.min(a, b)`, `gc.max(a, b)` | Whole-number maths |
| `gc.sqrt(x)` | Square root of a `float` |
| `gc.BitValue(n, bit)` | That bit, 0 or 1 |
| `gc.bswap32(n)` | The 4 bytes in reverse order |
| `gc.copy(from, to, bytes)` | Copies memory |
| `gc.fill(to, bytes, value)` | Fills memory with a byte value |
| `gc.fill32(to, count, value)` | Fills memory with a 4-byte value, such as a colour |
| `gc.rectfill(to, width, height, linesize, value)` | Fills a rectangle of bytes |
| `gc.cstr_len(p)`, `gc.cstr_convert(p, length)` | Length of a C string, and its conversion to a Ground string |
| `gc.ReadAllText(path)` | The contents of a file (Windows only) |
| `gc.linux`, `gc.windows` | `true` on that system |
| `GC_CurrentExeDir` | The program’s folder on Windows, the current folder on Linux |
| `GC_CreateThread(f)`, `GC_Clone(f)` | Starts a thread on Windows, on Linux |

In the `sdl3` template, `PlotSprite` and `PlotSheetSprite` copy images to the screen. `bertus.g` shows how.

`assert` is meant for tests. On Linux its message leaves out the line number, and the program still exits with code 0.

### Keywords

`and` `asm` `break` `class` `continue` `dll` `else` `false` `for` `function` `group` `if` `in` `not` `null` `or` `poke` `return` `this` `true` `volatile` `while`

`poke` sets variables of the `retrovm` template.

Comments are `// to the end of the line` or `/* across lines */`.

## 13. Known limits

Check this list first when a program does not compile or prints something strange. Each item was seen while testing for this manual.

| What you wrote | What happens | Write instead |
| --- | --- | --- |
| `a += 2;` | “Undeclared variable a” | `a = a + 2;` |
| `a[0]++;` | “Expected ‘;’” | `a[0] = a[0] + 1;` |
| `int i` twice in one function | “i already defined” | Another name, or a range loop |
| `println(chr$(65));` | Garbage | Store it in a `string` first |
| A call with too many values | The compiler crashes | Match the declaration |
| A call with too few values | Garbage in the rest | Match the declaration |
| `p != null and p.x > 0` | Crashes when `p` is null | Two nested `if` statements |
| `names[0] = "x";` on a `string` array | Assembler error | Separate string variables |
| `list[0] = Point(1, 2);` | Assembler error | Set each field |
| Returning a local class instance | Garbage in the fields | Pass an instance in |
| `sizeof(string)`, `sizeof(bool)` | The compiler crashes | 256 and 1 |
| `5.5 % 2` | Wrong result | Whole numbers only |

## 14. Where to go next

The `Examples` folder is the best next step. In rising order of difficulty:

1. `sudoku.g`: a console solver with functions, recursion and a two-dimensional array.
2. `snippet_squares.g` and `snippet_fern.g`: a picture in under 40 lines each.
3. `raylib_intro.g` and `gpu_circles.g`: effects that run on the graphics card.
4. `snake.g`, `bugs.g`, `tetrus.g` and `bertus.g`: complete games with sprites and sound.
5. `mode7.g`, then `mode7_optimized1.g` and `mode7_optimized2.g`: one effect in plain Ground, with inline assembly, and with two threads.
6. `unittests.g`: short checks of nearly every language feature, useful as a syntax reference.
