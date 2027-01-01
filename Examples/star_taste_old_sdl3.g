// Come Taste The Stars

#template sdl3

#include graphics_defines1280x720.g
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library sdl3_mixer SDL3_mixer.dll SDL3_mixer

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt

asm data {texture_p dq 0}
ptr surface = sdl3_image.IMG_Load("image/come_taste_the_stars.png");
if (surface == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }
SDL_Surface* convertedSurface = sdl3.SDL_ConvertSurface(surface, g.SDL_PIXELFORMAT_ARGB8888);
ptr surfacePixels = *convertedSurface.pixels;
g.[texture_p] = surfacePixels;
u32[1024,1024] ThePicture = g.[texture_p];

int arraySize = SCREEN_WIDTH * SCREEN_HEIGHT * 8 * 2;
int[] precalcValues = cruntime.calloc(1, arraySize);


class ColorRGB {
    int red;
    int green;
    int blue;
    function ToInteger() {
        return (65536 * this.red) + (256 * this.green) + this.blue;
    }
}

class Vector2d {
	float x;
	float y;
	function Subtract(int x2, int y2) {
		this.x = x2 - this.x;
		this.y = y2 - this.y;
	}
	function Length() : float {
		float mult = (this.x * this.x)+(this.y * this.y);
		float result = sdl3.SDL_sqrt(mult);
		return result;
	}
}

function validRadian(float radian) : float {
	float valid = radian;
	while (valid > 6.283185307) {
		valid = valid - 6.283185307;
	}
	while (valid < 0.0) {
		valid = valid + 6.283185307;
	}
	return valid;
}

u32[512] palette = [];
for (int i = 0; i < 512; i++) {
	ColorRGB color;
    color.red = 128.0 + (127.0 * sdl3.SDL_sin(validRadian(6.283185307 * (i / 128.0))));
    color.green = 128.0 + (127.0 * sdl3.SDL_sin(validRadian(6.283185307 * (i / 256.0))));
    color.blue = 128.0 + (127.0 * sdl3.SDL_sin(validRadian(6.283185307 * (i / 512.0))));
    palette[i] = color.ToInteger();
}

sdl3.SDL_Init(g.SDL_INIT_VIDEO);
ptr window = sdl3.SDL_CreateWindow("Come Taste The Stars", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, SCREEN_WIDTH, SCREEN_HEIGHT);
sdl3.SDL_SetRenderVSync(renderer, 1);
sdl3.SDL_HideCursor();

int spaceCount = 0;
int frameCount = 0;
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
byte[128] event = [];
u32* eventType = &event[0];
u32* eventScancode = &event[24];
bool StatusRunning = true;
int loopStartTicks = 0;
int debugBestTicks = 0xffff;
int pitch = SCREEN_LINESIZE;
bool thread1Busy = false;
bool thread2Busy = false;
int offsetCounter = 0;


function Precalc_loop(int y) {
    Vector2d vect = Vector2d(0, SCREEN_HEIGHT_D2 - y);
	for (x in 0 ..< SCREEN_WIDTH) {
		vect.x = SCREEN_WIDTH_D2 - x;
		float length = vect.Length();

		float radAngle = sdl3.SDL_atan2(vect.y, vect.x);
		float anglePosition = (validRadian(radAngle) * 512.0) / 3.141592;

		float distance = (100.0 * 200.0) / (( length * 0.4 ) + 20.0);
		int dist = distance;
		int anglePosInt = anglePosition + 1024;

		int index = y * SCREEN_WIDTH * 2;
		index = index + (x*2);
		precalcValues[index] = dist;
		precalcValues[index+1] = anglePosInt;
	}
}

bool gotoSun = false;


function Draw_loop(int y) {
	int index = y * SCREEN_WIDTH * 2;
	u32* pixelBase = &pixels[0, y];
	int pictureOffsetX = frameCount << 1;
	int pictureOffsetY = offsetCounter;

	for (x in 0 ..< SCREEN_WIDTH) {
		int dist = precalcValues[index];
		int anglePosInt = precalcValues[index+1];

		int posX = (anglePosInt + pictureOffsetX) and 0x3ff;
		int posY = (dist + pictureOffsetY);
		if (gotoSun) {
			if (posY > 1023)
				posY = 1023;
		} else {
			if (posY > 888)
				posY = posY - 888;
		}
		
		if (!gotoSun) {
			if (dist > 888)
				*pixelBase = 0xff000000;
			else
				*pixelBase = ThePicture[posX, posY];
		}
		else
			*pixelBase = ThePicture[posX, posY];

		index = index + 2;
		pixelBase = pixelBase + 4;
	}
}

for (int y = 0; y < SCREEN_HEIGHT; y++)
	Precalc_loop(y);


function writeText(ptr renderer, float x, float y, string text) {
	sdl3.SDL_SetRenderScale(renderer, 2.0, 2.0);
	sdl3.SDL_SetRenderDrawColor(renderer, 0x00, 0x00, 0x00, 0xff);
	sdl3.SDL_RenderDebugText(renderer, x+0.5, y+0.5, text);
	sdl3.SDL_SetRenderDrawColor(renderer, 0xef, 0xe0, 0xe0, 0xe0);
	sdl3.SDL_RenderDebugText(renderer, x, y, text);
}

function SpaceWrite(int frameTime, string skyWrite) {
	if (frameCount > frameTime and frameCount < (frameTime+480))
		writeText(renderer, 125.0, 174.0, skyWrite);
}

function RenderTexts() {
	//if (spaceCount > 0)
	//   writeText(renderer, 10.0, 10.0, spaceCount);
	SpaceWrite(433,  "         Flying through Space is a Bliss        ");
	SpaceWrite(1380, "              You feel the Eternity             ");
	SpaceWrite(2308, "         You feel the pull from the Stars       ");
	SpaceWrite(3227, "  Large Energy masses that curve Space and Time ");
	SpaceWrite(4606, "        You feel like the fastest Mosquito      ");
	SpaceWrite(5533, "               Come Taste the Stars             ");
	SpaceWrite(6450, "              Anywhere is Your Home             ");
	SpaceWrite(7371, "              Master Of The Universe            ");
	SpaceWrite(8290, "       You go deeper and deeper in the Abyss    ");
	SpaceWrite(10136," Who can defy you? You are Small but Powerful!  ");
	SpaceWrite(11746,"          The very top of All Creation          ");
	SpaceWrite(12667,"          You will Colonize and Multiply!       ");
	SpaceWrite(13700,"                       Ai...                    ");

	if (frameCount > 14200)
		StatusRunning = false;
}

function Thread2() {
	while (StatusRunning) {
		if (thread2Busy) {
			for (int y = (SCREEN_HEIGHT / 2); y < SCREEN_HEIGHT; y++)
				Draw_loop(y);
			thread2Busy = false;
		}
	}
}

#windows  GC_CreateThread(Thread2);
#linux    GC_Clone(Thread2);

#include soundtracker.g
bool soundOK = SoundtrackerInit("sound/mod/stardust memory.mod");
if not (soundOK) {
	string error = sdl3.SDL_GetError();
	println(error);
	return;
}

//frameCount = 3*888;  // speed up seeing the sun.
while (StatusRunning)
{
	while (sdl3.SDL_PollEvent(&event[0])) {
		if (*eventType == g.SDL_EVENT_QUIT)
			StatusRunning = false;
		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE)
				StatusRunning = false;
			if (*eventScancode == g.SDL_SCANCODE_SPACE)
				spaceCount = frameCount;
		}
	}

	sdl3.SDL_LockTexture(texture, null, &pixels, &pitch);
	g.[pixels_p] = pixels;
	thread1Busy = StatusRunning;
	thread2Busy = StatusRunning;
	loopStartTicks = sdl3.SDL_GetTicks();

	if (thread1Busy) {
		for (y = 0; y < (SCREEN_HEIGHT / 2); y++)
			Draw_loop(y);
		thread1Busy = false;
	}
	while (thread2Busy) { }

	int currentTicks = sdl3.SDL_GetTicks() - loopStartTicks;
	if (currentTicks < debugBestTicks && currentTicks != 0)
		debugBestTicks = currentTicks;
	sdl3.SDL_UnlockTexture(texture);

	sdl3.SDL_RenderTexture(renderer, texture, null, null);
	RenderTexts();

	sdl3.SDL_RenderPresent(renderer);

	frameCount++;
	offsetCounter = offsetCounter + 4;
	if (!gotoSun) {
		if (offsetCounter >= 888) {
			offsetCounter = offsetCounter - 888;
			if (frameCount >= 13400)
				gotoSun = true;
		}
	} else {
		if (offsetCounter > 1023)
			offsetCounter = 1023;
	}
}

while (thread2Busy) { }


SoundtrackerFree();
sdl3.SDL_ShowCursor();
sdl3.SDL_DestroyTexture(texture);
sdl3.SDL_DestroySurface(convertedSurface);
sdl3.SDL_DestroySurface(surface);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();

cruntime.free(precalcValues);

//string showStr = "Best innerloop time: " + debugBestTicks + "ms";
//sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_INFORMATION, "Message", showStr, null);
