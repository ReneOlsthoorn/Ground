// fire
// ground logo created using: https://fontmeme.com/futuristic-fonts/

#template raylib

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #include msvcrt.g
#windows #dllalias cruntime msvcrt

#define nrPaletteElements 256

dll raylib function LoadImage(string fileName) : raylib_Image;
dll raylib function UnloadImage(raylib_Image image);

int frameCount = 0;
byte[SCREEN_WIDTH, SCREEN_HEIGHT] coolPixels = null;
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = [] asm;
u32 seedRandom = 123123;
int coolmapWidth = SCREEN_WIDTH;
int coolmapHeight = SCREEN_HEIGHT;
u32[nrPaletteElements] palette = [];
int paletteCounter = 0;
int arraySize = SCREEN_WIDTH * SCREEN_HEIGHT;
coolPixels = cruntime.calloc(1, arraySize);
byte[] fireBufferNew = cruntime.calloc(1, arraySize);
byte[] fireBufferOld = cruntime.calloc(1, arraySize);
int loopStartTicks = 0;
int coolingMapHeight = SCREEN_HEIGHT;
int coolingMapOffset = coolingMapHeight - 1;
asm data {logo_p dq 0}

// Create the Window
raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Fire");
raylib.SetTargetFPS(60);
raylib.InitAudioDevice();

raylib_Image logoImage = raylib.LoadImage(GC_CurrentExeDir + "/image/groundlogo_960x109.png");
if (logoImage.data == null or logoImage.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8A8) {
	while (!raylib.WindowShouldClose()) {
		raylib.BeginDrawing();
		raylib.ClearBackground(COLOR_WHITE);
		raylib.DrawText("The image file cannot be found!", 20, 20, 30, COLOR_BLACK);
		raylib.EndDrawing();
	}
	raylib.CloseAudioDevice();
	raylib.CloseWindow();
	return;
}
g.[logo_p] = logoImage.data;

// The fire is drawn in the pixels array, which is copied to this texture every frame.
g.[pixels_p] = pixels;
raylib_Image fireImage;
fireImage.data = pixels;
fireImage.width = SCREEN_WIDTH;
fireImage.height = SCREEN_HEIGHT;
fireImage.mipmaps = 1;
fireImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D fireTexture = raylib.LoadTextureFromImage(fireImage);

function msys_frand(u32* seed) : float
{
	seed[0] = seed[0] * 0x343FD + 0x269EC3;
	u32 a = (seed[0] >> 9) or 0x3f800000;

	float floatedA;
	asm {
		movss    xmm0, dword [a@msys_frand]
		cvtss2sd xmm1, xmm0
		movq     qword [floatedA@msys_frand], xmm1
	}
	float res = floatedA - 1.0;
	return res;
}

function SetWhites() {
	int aantalWhites = (coolmapHeight * coolmapWidth) / 50;
	int width = coolmapWidth - 6;
	int height = coolmapHeight - 6;
	for (int w = 0; w < aantalWhites; w++) {
		int newX = msys_frand(&seedRandom) * width;
		int newY = msys_frand(&seedRandom) * height;
		newX = newX + 3;
		newY = newY + 3;
		coolPixels[newX,newY] = 0xff;

		coolPixels[newX,(newY-1)] = 0xff;
		coolPixels[(newX-1),newY] = 0xff;
		coolPixels[(newX-1),(newY-1)] = 0xff;

		coolPixels[newX,(newY+1)] = 0xff;
		coolPixels[(newX+1),newY] = 0xff;
		coolPixels[(newX+1),(newY+1)] = 0xff;
	}
}

function AverageTheField() {
	int width = coolmapWidth - 2;
	int height = coolmapHeight - 2;
    for (int n = 0; n < 20; n++)
    {
        for (int x = 0; x < width; x++)
        {
            for (int y = 0; y < height; y++)
            {
				int theX = x + 1;
				int theY = y + 1;

                u32 coolValue = coolPixels[theX,theY] and 0xff;
                u32 coolBoven = coolPixels[theX,(theY-1)] and 0xff;
                u32 coolOnder = coolPixels[theX,(theY+1)] and 0xff;
                u32 coolLinks = coolPixels[(theX-1),theY] and 0xff;
                u32 coolRechts = coolPixels[(theX+1),theY] and 0xff;

				int average = coolValue + coolBoven + coolOnder + coolLinks + coolRechts;
				average = average / 5;
				coolPixels[theX,theY] = average;
            }
        }
    }
}

class ColorRGB {
    int red;
    int green;
    int blue;
    function ToInteger() : int {    // Raylib colors are 0xAABBGGRR.
        return 0xff000000 + (this.blue << 16) + (this.green << 8) + this.red;
    }
}

function CreateGradient(int nrSteps, ColorRGB startColor, ColorRGB endColor) {
	ColorRGB color;
	float fSteps = nrSteps;

    for (int i = 0; i < nrSteps; i++) {
        color.red = startColor.red + (i * ((endColor.red - startColor.red) / fSteps));
        color.green = startColor.green + (i * ((endColor.green - startColor.green) / fSteps));
        color.blue = startColor.blue + (i * ((endColor.blue - startColor.blue) / fSteps));
        palette[paletteCounter] = color.ToInteger();
		paletteCounter++;
    }
}


// Create the coolingMap
SetWhites();
AverageTheField();

// Create the palette colors
CreateGradient(64, ColorRGB(0,0,0), ColorRGB(0x8b,0,0));
CreateGradient(64, ColorRGB(0x8b,0,0), ColorRGB(0xff,0,0));
CreateGradient(64, ColorRGB(0xff,0,0), ColorRGB(0xff,0xff,0));
CreateGradient(64, ColorRGB(0xff,0xff,0), ColorRGB(0xff,0xff,0xff));

raylib_Music music = raylib.LoadMusicStream(GC_CurrentExeDir + "/sound/mod/monday - random voice.mod");
raylib.PlayMusicStream(music);

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	loopStartTicks = raylib.GetTime() * 1000.0;

	asm {SpeedFireLoop:}
	asm {
		mov	rcx, GC_SCREEN_WIDTH*(GC_SCREEN_HEIGHT-1)
		mov rdx, [fireBufferNew@main]
		add rdx, GC_SCREEN_WIDTH
		mov r8, [fireBufferOld@main]
		call Utils_CopyArray
	}

	coolingMapOffset = coolingMapOffset + 2;
	if (coolingMapOffset >= (coolingMapHeight-1))
		coolingMapOffset = 0;

	for (int f = 0; f < SCREEN_WIDTH; f++)
		fireBufferOld[(SCREEN_WIDTH*(SCREEN_HEIGHT-3))+f] = 0xff;

asm {
  push	rsi
  push  rdi
  mov	rcx, 0
  mov	rsi, [logo_p]
  mov	rdi, [fireBufferOld@main]
  add	rdi, GC_SCREEN_WIDTH*200
.logoPixel:
  mov	eax, [rsi+rcx*4]
  cmp	eax, 0
  je	.nextLogoPixel
  mov	al, 0xbf
  mov	[rdi+rcx], al
.nextLogoPixel:
  add	rcx, 1
  cmp	rcx, GC_SCREEN_WIDTH*108
  jne	.logoPixel
  pop	rdi
  pop   rsi
}

	for (int y = 0; y < (SCREEN_HEIGHT-1); y++) {
		int coolingY = (y + coolingMapOffset) % SCREEN_HEIGHT;
		int coolingPosY = coolingY * SCREEN_WIDTH;
asm {
  mov	rcx, [y@main]
  mov	rdx, [coolingPosY@main]
  call	ASM_Fire
}
	}

	// The first frame repeats the loop for 100 ms, so the fire is already burning when it is shown.
	int currentTicks = (raylib.GetTime() * 1000.0) - loopStartTicks;
	if ((currentTicks < 100) and (frameCount == 0)) {
asm {
  jmp	SpeedFireLoop
}
	}

	raylib.UpdateTexture(fireTexture, pixels);

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	raylib.DrawTexture(fireTexture, 0, 0, COLOR_WHITE);
	raylib.EndDrawing();

	frameCount++;
}

raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.UnloadTexture(fireTexture);
raylib.UnloadImage(logoImage);
raylib.CloseWindow();

cruntime.free(coolPixels);
cruntime.free(fireBufferOld);
cruntime.free(fireBufferNew);


asm procedures {
ASM_Fire:
	;rcx = y
	;rdx = coolingPosY
	push rsi
	push rdi
	push r12
	push r13
	push r14
	push r15

	mov r8, GC_SCREEN_HEIGHT
	sub r8d, ecx

	mov r9, [palette@main]
	mov r11, 0
	mov r12, 0
	mov r10, [fireBufferNew@main]
	mov r15, [coolPixels@main]
	add r15, rdx                ; r15 = fire_coolingMap + coolingPosY
	mov rdi, [pixels_p]
	mov r14, [fireBufferOld@main]
	mov r13, GC_SCREEN_WIDTH

	mov eax, ecx
	mul r13d

	add r14, rax           ; r14 = fireBufferOld+(y*screenDimx)
	add r10, rax           ; r10 = fireBufferNew+(y*screenDimx)

	shl eax, 2             ; rdi = pixels+(y*screenDimx*4)
	add rdi, rax

	sub r13, 1			   ; fire-effect cannot do the first and last pixel.
	mov edx, 0

	mov ecx, 1				; fire-effect cannot do the first and last pixel.
.newPoint:
	mov eax, 0 
	mov r12b, [r15+rcx]    ;  BYTE cooling = coolingMap[coolingPosY+x]; al = cooling
	shr r12, 3
	mov r11b, [r14+rcx]    ;  BYTE fireValue = fireBufferOld[pos];
	mov dx, r11w
	add dx, r11w
	mov r11b, [r14+rcx+1]    ;  BYTE fireValue = fireBufferOld[pos];
	add dx, r11w
	mov r11b, [r14+rcx-1]    ;  BYTE fireValue = fireBufferOld[pos];
	add dx, r11w

	shr dx, 2
	mov r11w, dx

	sub r11w, r12w
	cmp r8w, 2
	jle .ClearAndNext
	cmp r11w, 22
	jge .volgende
.ClearAndNext:
	mov r11w, 0
	mov [r10+rcx], r11b
	mov dword [rdi+rcx*4], 0xff000000
	jmp .Next
.volgende:
	mov [r10+rcx], r11b

	mov eax, [r9+r11*4] ; lookup the fireGradient and put it an the screen.
	mov [rdi+rcx*4], eax
.Next:
	add ecx, 1

	cmp ecx, r13d
	jl .newPoint

	pop r15
	pop r14
	pop r13
	pop r12
	pop rdi
	pop rsi
	ret
}

