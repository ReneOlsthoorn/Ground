
// Precalculated colorcycling plasma with a smoothscroller.

#template retrovm

#include graphics_defines960x560.g

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #include msvcrt.g
#windows #dllalias cruntime msvcrt
#windows #include kernel32.g

#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library xmp libxmp.dll xmp
#library box2d libbox2d.dll box2d
#define NR_BALLS 40
#define PIXELS_PER_METER 32

#windows ptr processHandle = kernel32.GetCurrentProcess();
#windows int oldPriorityClass = kernel32.GetPriorityClass(processHandle);
#windows kernel32.SetPriorityClass(processHandle, KERNEL32_HIGH_PRIORITY_CLASS);
#windows ptr thread1Handle = kernel32.GetCurrentThread();
#windows int oldThread1Prio = kernel32.GetThreadPriority(thread1Handle);
#windows kernel32.SetThreadPriority(thread1Handle, g.kernel32_THREAD_PRIORITY_TIME_CRITICAL);  // Realtime priority gives us the best chance for 60hz screenrefresh.

sdl3.SDL_Init(g.SDL_INIT_VIDEO + g.SDL_INIT_AUDIO);
ptr window = sdl3.SDL_CreateWindow("Retro VM", g.Graphics_ScreenDIMx, g.Graphics_ScreenDIMy, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, g.Graphics_ScreenDIMx, g.Graphics_ScreenDIMy);
sdl3.SDL_SetRenderVSync(renderer, 1);

u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
int pitch = g.Graphics_ScreenLineSize;
int xscrollNeedle = 0;
int scrollTextNeedle = 0;
int whichLineToScroll = 16;
byte* scrollText = `Smoothscroller written in Ground!                            \
You are very \8f\8f old \8f\8f if you recognize the font.    \
The used template is called "retrovm" and contains a character buffer and charcolor buffer, just like the C64.    \
It also contains a Copper look-a-like function just like the Amiga.                      `;
bool StatusRunning = true;
bool thread1Busy = false;
bool thread2Busy = false;
int loopStartTicks = 0;
int debugBestTicks = 0xffff;
g.[screenmode] = g.TEXT1_FONT32;
g.[next_copperline] = -1;

byte[] font32_p_original = cruntime.calloc(1, 256 * 32);
byte[] font256_p_original = cruntime.calloc(1, 256 * 256);
g.[font32_p] = font32_p_original;
g.[font256_p] = font256_p_original;

g.[bg_image_p] = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * SCREEN_PIXELSIZE);
u32[960,560] bg_image = g.[bg_image_p];

asm data {plasma_p dq 0}
g.[plasma_p] = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * SCREEN_PIXELSIZE);
u32[960,560] plasma = g.[plasma_p];
asm data {plasma_palette dd 256 dup(0)}
u32[256] palette = g.plasma_palette;

class ColorRGB {
    int red;
    int green;
    int blue;
    function ToInteger() {
        return 0xff000000 + (65536 * this.red) + (256 * this.green) + this.blue;
    }
}

for (int i = 0; i < 256; i++) {
	ColorRGB color;
    color.red = 128.0 + (127.0 * cruntime.sin(6.283185307 * (i / 64.0)));
    color.green = 128.0 + (127.0 * cruntime.sin(6.283185307 * (i / 128.0)));
    color.blue = 128.0 + (127.0 * cruntime.sin(6.283185307 * (i / 256.0)));
    palette[i] = color.ToInteger();
}


ptr fontSurface = sdl3_image.IMG_Load("image/charset16x16.png");
if (fontSurface == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }
ptr convFontSurface = sdl3.SDL_ConvertSurface(fontSurface, g.SDL_PIXELFORMAT_ARGB8888);
SDL_Surface* psurface = convFontSurface;
u32* surfacePixels = *psurface.pixels;

function ConvertFonts(u32* source, byte* fontchar256, u16* fontchar32) {
	// fontchar256: We convert to a 256x256 byte characterset, which contains 256 bytes for each character. The character is 16x16 bytes. Byte value 0 = background, value 255 = foreground.
	// fontchar32:  We convert to a 2*16 byte characterset, which contains 32 bytes for each character. The character is 2x16 bytes. The first 2 bytes contain the 16 bits of the first row.
	for (int c = 0; c < 256; c++) {
		int sourceRow = c / 16;
		int sourceCol = c % 16;
		for (int x = 0; x < 16; x++) {
			for (int y = 0; y < 16; y++) {
				int theIndex = (sourceRow * 16 * 16 * 16) + (sourceCol * 16) + (y * 16 * 16) + x;
				u32 pixel = source[theIndex];
				int pixelIsSet = 0;
				if ((pixel & 0x00ffffff) > 0)
					pixelIsSet = 1;
				else
					pixelIsSet = 0;
				if (pixelIsSet == 1)
					fontchar256[(c * 16 * 16) + (y * 16) + x] = 0xff;
				else
					fontchar256[(c * 16 * 16) + (y * 16) + x] = 0;

				fontchar32[(c * 16) + y] = fontchar32[(c * 16) + y] | (pixelIsSet << (15 - x));
			}
		}
	}
}
ConvertFonts(surfacePixels, g.[font256_p], g.[font32_p]);

sdl3.SDL_DestroySurface(fontSurface);
sdl3.SDL_DestroySurface(convFontSurface);


g.[colortable_p] = g.colorpalette256;
g.[screentext1_p] = cruntime.calloc(1, g.GC_Screen_TextSize);
g.[screentext4_p] = cruntime.calloc(1, g.GC_Screen_TextSize * 4);
g.[font32_charcolor_p] = cruntime.calloc(1, g.GC_Screen_TextSize);

u32[256] colors = g.[colortable_p];
byte[61,36] screenArray = g.[screentext1_p];
byte[61,36] colorsArray = g.[font32_charcolor_p];

function fillLine(int y, int charValue) {
    for (int x = 0; x < g.GC_Screen_TextColumns; x++) {
        screenArray[x,y] = charValue;
    }
}
// fill the screen with the special "bg_image" character (0xff)
for (int y = 0; y < g.GC_Screen_TextRows; y++) {
    if not (y >= whichLineToScroll-1 and y <= whichLineToScroll+1) {
        fillLine(y, 0xff);
    }
}
// fill the colors of the screen with backgroundcolor blue (value 6) and frontcolor lightblue (value e)
for (i = 0; i < g.GC_Screen_TextSize; i++) {
	colorsArray[i] = 0x6e;
}

// this moves the screentext 1 position to the left
function MoveScreenline(int lineNr) asm {
  push  r15
  push  rsi
  push  rdi
  mov	r8, [screentext1_p]
  mov   rax, [lineNr@MoveScreenline]
  mov   rcx, GC_Screen_TextColumns
  mul   rcx
  add   r8, rax
  mov	rsi, r8
  inc	rsi
  mov	rdi, r8
  mov	rcx, GC_Screen_TextColumns-1
  cld
  rep movsb
  pop   rdi
  pop   rsi
  pop   r15
}

// this rotates the special 0x8f character
function RotateChar(int theChar) asm {
  mov   rax, [theChar@RotateChar]
  shl   rax, 5
  mov   r8, [font32_p]
  add   r8, rax

  mov   cx, word [r8]
  mov   rax, [r8+2]
  mov   [r8], rax
  mov   rax, [r8+10]
  mov   [r8+8], rax
  mov   rax, [r8+18]
  mov   [r8+16], rax
  mov   eax, [r8+26]
  mov   [r8+24], eax
  mov   ax, [r8+30]
  mov   [r8+28], ax
  mov   [r8+30], cx

  mov   rcx, 15
.loop:
  ror   word [r8+rcx*2], 1
  dec   rcx
  jns   .loop
}


function Thread2() {
	while (StatusRunning) {
		if (thread2Busy) {
            asm { call DrawAllCRTLines }
			thread2Busy = false;
		}
	}
}

#windows ptr thread2Handle = GC_CreateThread(Thread2);
#windows kernel32.SetThreadPriority(thread2Handle, g.kernel32_THREAD_PRIORITY_TIME_CRITICAL);  // Realtime priority gives us the best chance for 60hz screenrefresh.
#linux   GC_Clone(Thread2);

function GC_Copper(int line) {
    if (line == 0) {
        g.[next_copperline] = whichLineToScroll * 16;
        g.[xscroll] = 0;
    }
    if (line == whichLineToScroll * 16) {
        g.[next_copperline] = (whichLineToScroll+1) * 16;
        g.[xscroll] = xscrollNeedle;
    }
    if (line == (whichLineToScroll+1) * 16) {
        g.[xscroll] = 0;
        g.[next_copperline] = 0;
    }
}
asm {
  lea   rax, [_f_GC_Copper]
  mov   [user_copper_p], rax
}
g.[next_copperline] = 0;   // Default next_copperline is -1, which triggers nothing. Let's trigger line 0.


bool plasmaArrayIsCalculated = false;

function PlasmaCalculation() {
	for (int y = 0; y < SCREEN_HEIGHT; y++) {
		for (int x = 0; x < SCREEN_WIDTH; x++) {
			u32 pixelColor;

			//pixelColor = plasma[x, y];
			int xyBufferOffset;
			asm {
				mov	rax, [y@PlasmaCalculation]
				mov	rdx, SCREEN_WIDTH*4
				mul	rdx
				mov r8, [x@PlasmaCalculation]
				shl r8, 2
				add	rax, r8
				mov	[xyBufferOffset@PlasmaCalculation], rax
				add	rax, [plasma_p]
				mov	edx, dword [rax]
				mov	[pixelColor@PlasmaCalculation], edx
			}

			if (plasmaArrayIsCalculated == false) {
				pixelColor = (128.0 + (127.0 * cruntime.sin(x / 32.0)) +
						 128.0 + (127.0 * cruntime.sin(y / 64.0)) + 
						 128.0 + (127.0 * cruntime.sin(cruntime.sqrt((x - SCREEN_WIDTH / 2.0) * (x - SCREEN_WIDTH / 2.0) + (y - SCREEN_HEIGHT / 2.0) * (y - SCREEN_HEIGHT / 2.0)) / 16.0)) + 
						 128.0 + (127.0 * cruntime.sin(cruntime.sqrt(x * x + y * y) / 64.0))
						 ) / 4;
				plasma[x,y] = pixelColor;
			}

			//bg_image[x, y] = palette[ (pixelColor + g.[frameCount]) % 256 ];
			asm {
				mov	edx, [pixelColor@PlasmaCalculation]
				add rdx, [frameCount]

				and rdx, 0xff
				shl	rdx, 2
				lea rax, [plasma_palette]
				mov	eax, [rax+rdx]

				mov rdx, [bg_image_p]
				mov	rcx, [xyBufferOffset@PlasmaCalculation]
				mov [rdx+rcx], eax
			}
		}
	}
	plasmaArrayIsCalculated = true;
}

int RandomSeed = 123123;
sdl3.SDL_srand(RandomSeed);


ptr ballSurface = sdl3_image.IMG_Load("image/3balls_32.png");
if (ballSurface == null) return;
ptr ballTexture = sdl3.SDL_CreateTextureFromSurface(renderer, ballSurface);
if (ballTexture == null) return;
sdl3.SDL_DestroySurface(ballSurface);

// Box2D works in meters, the screen in pixels. A ball of 32 pixels is 1 meter.
b2WorldDef worldDef = box2d.b2DefaultWorldDef();
worldDef.gravity.x = 0.0f;
worldDef.gravity.y = -300.0f / PIXELS_PER_METER;
worldDef.enableSleep = false;
b2WorldId world = box2d.b2CreateWorld(worldDef);

// The top of the ground is at 336 pixels, it runs from -1000 to 2000 pixels.
b2BodyDef groundDef = box2d.b2DefaultBodyDef();
groundDef.position.x = 500.0f / PIXELS_PER_METER;
groundDef.position.y = (336.0f / PIXELS_PER_METER) - 1.0f;
b2BodyId ground = box2d.b2CreateBody(world, groundDef);

b2Polygon groundBox = box2d.b2MakeBox(1500.0f / PIXELS_PER_METER, 1.0f);
b2ShapeDef groundShapeDef = box2d.b2DefaultShapeDef();
groundShapeDef.material.friction = 1.0f;
box2d.b2CreatePolygonShape(ground, groundShapeDef, groundBox);

b2Circle circle;
circle.center.x = 0.0f;
circle.center.y = 0.0f;
circle.radius = 0.5f;

// Box2D uses the highest restitution of the two shapes, so 0.9 is also the bounce on the ground.
// Keep the friction at 0.4. With 1.0 (the Chipmunk value) the balls block each other and pile up on the screen.
b2ShapeDef ballShapeDef = box2d.b2DefaultShapeDef();
ballShapeDef.density = 1.0f;
ballShapeDef.material.friction = 0.4f;
ballShapeDef.material.restitution = 0.9f;

// All balls start left of the screen, where they wait to be shot.
b2BodyDef ballDef = box2d.b2DefaultBodyDef();
ballDef.type = b2BodyType_b2_dynamicBody;
ballDef.position.x = -114.0f / PIXELS_PER_METER;
ballDef.position.y = 450.0f / PIXELS_PER_METER;

b2BodyId[NR_BALLS] balls = [];
int ballToShoot = 0;

for (int b = 0 ; b < NR_BALLS; b++) {
	b2BodyId tmpBody = box2d.b2CreateBody(world, ballDef);
	balls[b] = *tmpBody;
	box2d.b2CreateCircleShape(balls[b], ballShapeDef, circle);
	ballDef.position.x = ballDef.position.x - 2.0f;
}
f32 timeStep = 1.0f / 60.0f;
int subSteps = 4;

f32[4] ballSrcRect = [0,0,32,32];    // y=0: voetbal, y=32: tennisbal, y=64: kogel
f32[4] ballDestRect = [0,0,32,32];

string soundFile = "sound/mod/mlp desire n-tracker.mod";
#include soundtracker_xmp.g
if (SoundtrackerInit(soundFile, 100) == false) {
	SimpleMessage("Cannot play " + soundFile);
	SoundtrackerFree();
	sdl3.SDL_Quit();
	return;
}


function IsBallUsable(int ballIndex) : bool {
	b2Vec2 ballPos = box2d.b2Body_GetPosition(balls[ballIndex]);
	float ballX = ballPos.x * PIXELS_PER_METER;
	return (ballX < -20.0 or ballX > 980.0);
}


while (StatusRunning)
{
	/*   PLAY MUSIC AND UPDATE THE SONG POSITION   */
	SoundtrackerUpdate();

	while (sdl3.SDL_PollEvent(&event[0])) {
		if (*eventType == g.SDL_EVENT_QUIT) {
			StatusRunning = false;
		}
		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE) {
				StatusRunning = false;
			}
		}
	}

	sdl3.SDL_LockTexture(texture, null, &pixels, &pitch);

	g.[pixels_p] = pixels;
	thread1Busy = StatusRunning;
	thread2Busy = StatusRunning;
	loopStartTicks = sdl3.SDL_GetTicks();

	if (thread1Busy) {
        xscrollNeedle++;
        if (xscrollNeedle == 16) {
            xscrollNeedle = 0;
            MoveScreenline(whichLineToScroll);
            screenArray[g.GC_Screen_TextColumns-1, whichLineToScroll] = scrollText[scrollTextNeedle++];
            if (scrollText[scrollTextNeedle] == 0) {
                scrollTextNeedle = 0;
            }
        }
        if (g.[frameCount] % 3 == 0) {
            RotateChar(0x8f);
        }

		PlasmaCalculation();

		int currentTicks = sdl3.SDL_GetTicks() - loopStartTicks;
		if (currentTicks < debugBestTicks) {
			debugBestTicks = currentTicks;
		}

		thread1Busy = false;
	}
	while (thread2Busy) { }

	sdl3.SDL_UnlockTexture(texture);
	sdl3.SDL_RenderTexture(renderer, texture, null, null);


    if (g.[frameCount] % 10 == 0) {
		ballToShoot++;
		if (ballToShoot == NR_BALLS)
			ballToShoot = 0;
			
		int usableCounter = 0;
		while (!IsBallUsable(ballToShoot)) {
			ballToShoot++;
			if (ballToShoot == NR_BALLS)
				ballToShoot = 0;
			usableCounter++;
			if (usableCounter == NR_BALLS)
				break;
		}

		if (usableCounter != NR_BALLS) {
			int tmp = sdl3.SDL_rand_r(&RandomSeed, 100);
			b2Vec2 shootPos;
			shootPos.x = 980.0f / PIXELS_PER_METER;
			shootPos.y = (400.0f + tmp) / PIXELS_PER_METER;
			b2Rot shootRot = box2d.b2Body_GetRotation(balls[ballToShoot]);
			box2d.b2Body_SetTransform(balls[ballToShoot], shootPos, shootRot);

			int newSpeed = 0;
			newSpeed = sdl3.SDL_rand_r(&RandomSeed, 500);
			newSpeed = -200 - newSpeed;
			b2Vec2 shootVel;
			shootVel.x = (0.0f + newSpeed) / PIXELS_PER_METER;
			shootVel.y = 0.0f;
			box2d.b2Body_SetLinearVelocity(balls[ballToShoot], shootVel);
		}
    }

	box2d.b2World_Step(world, timeStep, subSteps);

	for (b = 0; b < NR_BALLS; b++) {
		b2Vec2 position = box2d.b2Body_GetPosition(balls[b]);
		b2Rot rotation = box2d.b2Body_GetRotation(balls[b]);
		float angle = box2d.b2Atan2(rotation.s, rotation.c);
		float angleDegrees = -angle * (180.0 / MATH_PI);

		ballSrcRect[1] = (b % 3) * 32;
		ballDestRect[0] = position.x * PIXELS_PER_METER;
		ballDestRect[1] = SCREEN_HEIGHT - (position.y * PIXELS_PER_METER);
		sdl3.SDL_RenderTextureRotated(renderer, ballTexture, ballSrcRect, ballDestRect, angleDegrees, null, g.SDL_FLIP_NONE);
	}

	sdl3.SDL_RenderPresent(renderer);

	asm { inc [frameCount] }
}

while (thread2Busy) { }

box2d.b2DestroyWorld(world);

SoundtrackerFree();
sdl3.SDL_DestroyTexture(texture);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_DestroyTexture(ballTexture);
sdl3.SDL_Quit();

cruntime.free(g.[font32_charcolor_p]);
cruntime.free(g.[screentext4_p]);
cruntime.free(g.[screentext1_p]);
cruntime.free(g.[font256_p]);
cruntime.free(g.[font32_p]);
cruntime.free(g.[plasma_p]);
cruntime.free(g.[bg_image_p]);

#windows kernel32.SetThreadPriority(thread1Handle, oldThread1Prio);  // Priority of the thread back to the old value.
#windows kernel32.SetPriorityClass(processHandle, oldPriorityClass);

//string showStr = "Best innerloop time: " + debugBestTicks + "ms";
//sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_INFORMATION, "Message", showStr, null);
