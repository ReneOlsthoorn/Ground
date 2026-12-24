
#template console


int i = 3;
assert(i == 3);


float f = 3.14159265;
assert(f == 3.14159265);


// Testing the kotlin look-a-like for loops. Definition of loop iterator j is not necessary.
i = 0;
for (j in 1..20)
	i = i + j;
assert(i == 210);


// Use the ..< range operator to exclude the rightvalue, which is handy for zero-indexed arrays.
i = 0;
for (j in 0 ..< 20)
	i = i + j;
assert(i == 190);


// Normal C look-a-like loop.
int loopNr = 30;
i = 0;
for (int k = 1; k < loopNr; k++) { i = i + k; }
assert(i == 435);


// Modify an int value using an typepointer.
i = 0x1ffff;
u64* u64_ptr = &i;
*u64_ptr = 3;
assert(i == 3);


// Modify an int using a pointer, which always points to a 64-bit value.
pointer iPtr = &i;
ptr alternate_iptr = &i;  // ptr is an alias for pointer.
*iPtr = 5;
assert(i == 5);


// Remember: Intel x86 is little endian, which proved to be a better choice over time than the Motorola 68000 big endian, because value's can expand without a problem.
i = 0x1ffffffff;
u32* u32p = alternate_iptr;
*u32p = 1;      // Clear the lower 32 bits.
assert(i == 0x100000001);
j = 0;
*(u32p+j) = 2;  // One node of the binary expression is a u32* and combining it with an integer must result in a u32* expression type, else this will fail.
assert(i == 0x100000002);
u32p[j] = 3;
assert(i == 0x100000003);
*(u32p) = 4;
assert(i == 0x100000004);


// Array style can also be used, which does the offset calculation for you. Useful for pixel arrays. Array indexes start at zero.
i = $1ffff;
u32p[0] = 0xFEDC1234;
u32p[1] = 2;
assert(i == 0x2fedc1234);


// A 64 value can be seen as a 2x4 byte array. u8 is equal to byte.
u8[2,4] u8array = &i;
u8array[1,0] = 0;
u8array[0,2] = 3;
assert(i == 0x3FEDC0034);


// At this moment, there are only two options for arrays: initialize it with a pointer or initialize it with dynamic allocated memory.
// Assigning an empty array triggers the dynamic allocation of memory. Then, you get an memory-index as value, so do not expect a memory pointer.
// If you want to convert the memory-index to a memory-pointer, use a construction that takes the address of the first element like &array[0];
byte[64,64] u8d = [];
u8d[56,31] = 0x53;  // set the first byte of the last 64-bit value of the first half of the array.
byte* u8p = &u8d[0];
assert(u8d[56,31] == *(u8p+2048-8));
assert(*(u8p+2048-8) == 0x53);



// You can define an array without size specification, but then an initialize is necessary.
int[] array = [ 1, 2, 4, 8, 16, 0x10000ffff ];
assert(array[4] == 16);


int[10,10] intArray10x10 = [ ];
array[1+(0.1*0.0),1+(0.1*0.0)] = 12;
assert(array[1,1] == 12);


// asm data will be inserted in the template near the end, at GC_INSERTIONPOINT_DATA
asm data {
unittest_extradata dq 0x2ffff
 dq 0x1fffe
 dd 1
 dd 2
 dq 3
}
ptr theExtraData = g.unittest_extradata;
u16 u16_ptr = *(theExtraData+8);
assert(u16_ptr == 65534);


u32 u32_var = *(theExtraData+20);
assert(u32_var == 2);


u64 u64_var = *(theExtraData+24);
assert(u64_var == 3);


assert(9*8*7*6*5*4*3*2*1 == 362880);


// Functions can be nested and they can use variables in previous scopes.
int outsideInt = 100;
function nest() {
    function nest2() {
        function nest3() {
            function nest4() {
                outsideInt = outsideInt + 1;
            }
            outsideInt = outsideInt + 1;
            nest4();
        }
        nest3();
        outsideInt = outsideInt + 1;
    }
    nest2();
    outsideInt = outsideInt + 1;
}
nest();
assert(outsideInt == 104);


// Classes can only be used at root level, or without a single function (not nested functions).
outsideInt = 100;
class TheClass {
	function methodNest() {
        outsideInt = outsideInt + 200;
	}
}
TheClass inst;
inst.methodNest();
assert(outsideInt == 300);


function classInsideFunction() {
	TheClass otherInst;
	otherInst.methodNest();
}
classInsideFunction();
assert(outsideInt == 500);


int outsideVariable = 400;
class ClassWithVars {
	int instVar;
	function method1(int i) {
		this.instVar = this.instVar + i;
		this.instVar = this.instVar + outsideVariable;
	}
	function method2() {
		this.instVar = 200;
		this.method1(100);
	}
}
int assertValue = 0;
function surrounded() {
    ClassWithVars k;
    k.method2();
    assertValue = k.instVar;
    assert(k.instVar == 700);
}
surrounded();
assert(assertValue == 700);


// Math priority rules check
i = 4 + 5 * 30 / 3;
assert(i == 54);


// Float calculations
float f1 = 1.1;
f1 = f1 + 11.2;
f1 = f1 / 3;
assert(f1 == 4.1);


// IF statement
i = 54;
if (i == 54) { i = 1; }
assert(i == 1);


// Using assembly
i = 54;
asm {
  mov   rax, [i@main]
  add   rax, rax
  mov   [i@main], rax
}
assert(i == 108);


string[] strArray = [ "Hello", "Horld" ];
byte* horldP = &strArray[1];
horldP[0] = 'W';
assert(strArray[1] == "World");


// Array parameters
string assertStrResult = "";
function fArrayTest(string[] arrayPar) {
    assertStrResult = arrayPar[1];
}
fArrayTest(strArray);
assert(assertStrResult == strArray[1]);


string str1 = "Hello, ";
string str2 = "World";
string str3 = str1 + str2;
assert(str3 == "Hello, World");


str1 = "Character: " + chr$(65);
assert(str1 == "Character: A");


// full assembly function
function fullAsmFunction(int j) asm {
  mov   rax, [j@fullAsmFunction]
  add   rax, rax
  mov   [j@fullAsmFunction], rax
  push  rbp
  mov   rbp, [rbp]      ; select the parent stackframe.
  mov   [i@main], rax
  pop   rbp
}
fullAsmFunction(80);
assert(i == 160);


class VarClass {
	float f1;
	int	i1;
	string str1;

	function method() {
        this.i1 = this.i1 + 3;
	}
}
VarClass vcInst;
vcInst.str1 = "Hello!";
vcInst.i1 = 5;
vcInst.method();
assert(vcInst.i1 == 8);


// Grouping
group testgroup {
    function gfun1() {
        i = 0xfecc;
    }
    function gfun2() {
        gfun1();
    }
}
testgroup.gfun2();
assert(i == 0xfecc);


int outsideScopeVar = 34;
class Actor {
	int x;
	int y;
	int arrivedAtIndex;
	int movex;
	int movey;
	bool falling;
	function jump(newX, newY) {
		this.movex = newX;
		this.movey = newY;
		this.falling = false;
		outsideScopeVar = outsideScopeVar + this.movex + this.movey;
	}
	function isArrivedAtBlock() {
		return (this.falling == false and this.movex == 0 and this.movey == 0);
	}
	function reset() {
		this.movex = 0;
		this.movey = 0;
		this.falling = false;
		this.arrivedAtIndex = -1;
	}
}
Actor actor;
actor.reset();
actor.x = 10;
actor.y = 20;
assert(actor.arrivedAtIndex == -1);
Actor[3] balls = [ ];
function initBall(int idx) {
	balls[idx].reset();
	balls[idx].x = actor.x+16;
	balls[idx].y = 20;
	balls[idx].falling = true;
}
function startBall() {
	initBall(0);
	balls[0].jump(32,48);
	if (balls[0].x == (actor.x+16) && balls[0].y == actor.y) {
		balls[0].arrivedAtIndex = 99;
		balls[0].jump(32,48);
	}
}
startBall();
assert(balls[0].arrivedAtIndex == 99);
assert(outsideScopeVar == 80+80+34);


int[] shape1List = [3,9];
int shapeCount;
function GoLevel() {
	shapeCount = sizeof(shape1List) / 8;
}
GoLevel();
assert(shapeCount == 2);


class UnitTestClass {
	int instvar;
	function method1() {
		this.instvar = this.instvar + 1;
	}
}
UnitTestClass unitTestClass1;
unitTestClass1.instvar = 80;
unitTestClass1.method1();
assert(unitTestClass1.instvar == 81);


int xx = 10;
class TheClass2 {
	function method() {
		xx = xx + 20;
	}
}
function deep1() {
	TheClass2 cl2;
	function deep2() {
		TheClass2 cl1;
		cl1.method();
		cl2.method();
	}
	deep2();
}
deep1();
assert(xx == 50);


float starZ = 218.2914243448;
i = 100;
assert(!((i > 200) or (starZ < 0.0)));


byte[15,15] board = [ ] asm;

function copyLine(ptr dest, string src) {
	ptr src_p = &src;
asm {
  mov	rdx, [src@copyLine]
  mov	r8, [dest@copyLine]
.loop:
  mov	al, [rdx]
  test	al, al
  jz	.exitloop
  cmp	al, '.'
  jne	.notempty
  mov	al, 0
  jmp	.setfield
.notempty:
  mov	al, 1
.setfield:
  mov	byte [r8], al
  inc	r8
  inc	rdx
  jmp	.loop
.exitloop:
}
}

function PlaceAchimsp16(int x, int y) {
	copyLine(&board[x,y++], ".......**");
	copyLine(&board[x,y++], "..*.*..*.");
}

PlaceAchimsp16(1,2);
assert(board[5,3] == 1);



function fun(f32* x) {
	*x = 64.0;
}
f32 f2 = 32.0;
fun(&f2);
int fInt = f2 / 8.0;
assert(fInt == 8);

f = 32.0;
f = 4.0 + f;
assert(f == 36.0);


int a7 = (2*5)+5+3+(4/2);
int b7 = 4*10;
int c7 = b7 / a7;
assert(c7 == 2);


class Klasse8 {
    i32 width;
    i32 height;

	function Add() {
		this.width++;
	}
}
Klasse8 inst8;
inst8.height = 15;
Klasse8* p8 = &inst8;
string result8 = "height = " + *p8.height;
assert(result8 == "height = 15");

*p8.height = 14;
result8 = "height = " + *p8.height;
assert(result8 == "height = 14");


bool b = false;
b = !true;
assert(b == false);


float[] route = [ 
	100.0, 0.0,
	200.0, 0.1,
	200.0, -0.1 ];

int routesize = sizeof(route) / sizeof(float);
assert(routesize == 6);


i8[2] waarden = [1,-4];
if not (waarden[1] < 0) {
	assert(false);
}
assert(countof(waarden) == 2);

int[4] gewoonIntWaarden = [5,6,7,8];
assert(sizeof(gewoonIntWaarden) == 32);
assert(countof(gewoonIntWaarden) == 4);

class BitmapFileHeaderPacked packed {
    u16 bfType;
    u32 bfSize;
    u16 bfReserved1;
    u16 bfReserved2;
    u32 bfOffBits;
}
class BitmapFileHeaderNotPacked {
    u16 bfType;
    u32 bfSize;
    u16 bfReserved1;
    u16 bfReserved2;
    u32 bfOffBits;
}
BitmapFileHeaderPacked bitmapTest1;
assert(sizeof(bitmapTest1) == 14);
assert(sizeof(BitmapFileHeaderNotPacked) == 16);

byte justAByte = 0b10000101;
assert(justAByte == 0x85);

justAByte = 0b.X..XX.X;
assert(justAByte == 0x4d);

justAByte = 'A';
assert(justAByte == 65);

#define TEST_DEFINE	16
#define TEST_SECOND	TEST_DEFINE * 2
assert(TEST_SECOND == 32);



i = 10;
for (i in 1..5)
	i = i + 20;
assert(i == 22);  // flow: i = 1 + 20;  i = 21 + 1;  Compare 22 with 5 larger, so exit.


inst8.width = 10;
assert(inst8.width == 10);

inst8.Add();
assert(inst8.width == 11);

inst8.width++;
assert(inst8.width == 12);


j = 10;
for (i in 1..5) {
	if (i == 2)
		continue;
	if (i == 4)
		break;
	j = j + 10;
}
assert(j == 30);  // flow: j=10+10, j=20+10



class CpVect {
	float x;
	float y;
}
CpVect cpvzero = CpVect(0.0, 0.0);
CpVect cpvTest = CpVect(120.0, 40.0);

function IsBallUsable() : bool {
	return (cpvTest.x < -20.0 or cpvTest.x > 980.0);
}
assert(!IsBallUsable() == true);



string scrollText = "A\8f\8fbcdef";
byte scrollTextVar = scrollText[1];
assert(scrollTextVar == 0x8f);
assert(scrollText[0] == 65);



#define NUMER_MULTIPLICATIONS 5
j = 7;
for (i in (NUMER_MULTIPLICATIONS-1) .. 1)
	j = j * i;
assert(j == 7*4*3*2*1);



byte[6] hallo = [ 'H', 'a', 'l', 'l', 'o', 0 ] asm;
string resultStr = "";

function MakeResultStr() {
	string tmpStr = gc.cstr_convert(hallo, gc.cstr_len(hallo));
	resultStr = resultStr + tmpStr;
}
MakeResultStr();
assert(resultStr == "Hallo");



int hexValue1 = 0xfffe43fe;
string hexResult1 = gc.hex$(hexValue1, 2);
assert(hexResult1 == "fe");

hexResult1 = gc.hex$(hexValue1, 8);
assert(hexResult1 == "fffe43fe");



Class Klass23 {
	string tmp;

	function setStr() {
		this.tmp = "Rene" + "Olsthoorn";
	}
}
Klass23 tmp23;
tmp23.tmp = "Rene2" + "Olsthoorn";
assert(tmp23.tmp == "Rene2Olsthoorn");

tmp23.setStr();
assert(tmp23.tmp == "ReneOlsthoorn");


if (gc.windows) {
    float f23 = GC_Float_Infinity;
    string f23str = f23;
    assert(f23str == "1.#INF000000");
}


volatile bool vbool = true;
asm {
  lea	rdx, [vbool@main]
  mov	qword [rdx], 0
}
assert(vbool == false);


class TestClass {
	int x;
}
TestClass tc;
tc.x = 3;
i = 3;
assert(i++ == 3);
assert(i++ == 4);
assert(tc.x++ == 3);
assert(tc.x++ == 4);


class b2BodyId struct
{
	i32 index1;
	u16 world0;
	u16 generation;
}

b2BodyId bodyTmp;
bodyTmp.index1 = 9;

b2BodyId[12] balls2 = [];
balls2[0].index1 = 10;
assert(bodyTmp.index1 == 9);
assert(balls2[0].index1 == 10);


i8 i90 = -10;
i90 = i90 + 2;
assert(i90 == -8);


int i91 = 0;
int i92 = 0;
while (i91 < 10) {
	i91 = i91 + 1;
	if (i91 >= 10)
		continue;
	i92 = i92 + 1;
}
assert(i92 == 9);


println("SUCCESS: unittests were completed with SUCCESS.");
