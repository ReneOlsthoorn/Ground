// Come Taste The Stars

#template raylib

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Come Taste The Stars");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();

asm data {texture_p dq 0}
raylib_Image starsImage = raylib.LoadImage(GC_CurrentExeDir + "/image/come_taste_the_stars.png");
if (starsImage.data == null) {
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
// The png has a palette. LoadImageColors converts it to 32-bit pixels. Raylib colors are 0xAABBGGRR.
ptr starsColors = raylib.LoadImageColors(starsImage);
raylib.UnloadImage(starsImage);
g.[texture_p] = starsColors;
u32[1024,1024] ThePicture = g.[texture_p];

int arraySize = SCREEN_WIDTH * SCREEN_HEIGHT * 8 * 2;
int[] precalcValues = cruntime.calloc(1, arraySize);

// The screen is drawn in the pixels array, which is copied to this texture every frame.
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);
raylib_Image screenImage;
screenImage.data = pixels;
screenImage.width = SCREEN_WIDTH;
screenImage.height = SCREEN_HEIGHT;
screenImage.mipmaps = 1;
screenImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D texture = raylib.LoadTextureFromImage(screenImage);

int frameCount = 0;
bool StatusRunning = true;
int loopStartTicks = 0;
int debugBestTicks = 0xffff;
bool thread1Busy = false;
bool thread2Busy = false;
int offsetCounter = 0;


class Vector2d {
	float x;
	float y;
	function Length() : float {
		float mult = (this.x * this.x)+(this.y * this.y);
		float result = gc.sqrt(mult);
		return result;
	}
}

// The clib include has no atan2, so use the x87 instruction. This works on both Linux and Windows.
function ArcTan2(float dy, float dx) : float {
	float angle;
	asm {
		fld    qword [dy@ArcTan2]
		fld    qword [dx@ArcTan2]
		fpatan
		fstp   qword [angle@ArcTan2]
	}
	return angle;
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

function Precalc_loop(int y) {
	Vector2d vect = Vector2d(0, SCREEN_HEIGHT_D2 - y);
	for (x in 0 ..< SCREEN_WIDTH) {
		vect.x = SCREEN_WIDTH_D2 - x;
		float length = vect.Length();

		float radAngle = ArcTan2(vect.y, vect.x);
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


function writeCentered(int y, string text) {
	int x = (SCREEN_WIDTH - raylib.MeasureText(text, 30)) / 2;
	raylib.DrawText(text, x+2, y+2, 30, COLOR_BLACK);
	raylib.DrawText(text, x, y, 30, 0xffe0e0ef);    // Raylib colors are 0xAABBGGRR.
}

function SpaceWrite(int frameTime, string skyWrite) {
	if (frameCount > frameTime and frameCount < (frameTime+480))
		writeCentered(348, skyWrite);
}

function RenderTexts() {
	SpaceWrite(433,  "Flying through Space is a Bliss");
	SpaceWrite(1380, "You feel the Eternity");
	SpaceWrite(2308, "You feel the pull from the Stars");
	SpaceWrite(3227, "Large Energy masses that curve Space and Time");
	SpaceWrite(4606, "You feel like the fastest Mosquito");
	SpaceWrite(5533, "Come Taste the Stars");
	SpaceWrite(6450, "Anywhere is Your Home");
	SpaceWrite(7371, "Master Of The Universe");
	SpaceWrite(8290, "You go deeper and deeper in the Abyss");
	SpaceWrite(10136,"Who can defy you? You are Small but Powerful!");
	SpaceWrite(11746,"The very top of All Creation");
	SpaceWrite(12667,"You will Colonize and Multiply!");
	SpaceWrite(13700,"Ai...");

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

raylib_Music music = raylib.LoadMusicStream(GC_CurrentExeDir + "/sound/mod/stardust memory.mod");
raylib.PlayMusicStream(music);

//frameCount = 3*888;  // speed up seeing the sun.
while (StatusRunning)
{
	raylib.UpdateMusicStream(music);

	// Thread2 calculates the lower half of the screen, while the main thread does the upper half.
	thread1Busy = StatusRunning;
	thread2Busy = StatusRunning;
	loopStartTicks = raylib.GetTime() * 1000.0;

	if (thread1Busy) {
		for (y = 0; y < (SCREEN_HEIGHT / 2); y++)
			Draw_loop(y);
		thread1Busy = false;
	}
	while (thread2Busy) { }

	int currentTicks = (raylib.GetTime() * 1000.0) - loopStartTicks;
	if (currentTicks < debugBestTicks && currentTicks != 0)
		debugBestTicks = currentTicks;

	raylib.UpdateTexture(texture, pixels);

	raylib.BeginDrawing();
	raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
	RenderTexts();
	raylib.EndDrawing();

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

	if (raylib.WindowShouldClose())    // window closed or Escape pressed
		StatusRunning = false;
}

raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();
raylib.UnloadTexture(texture);
raylib.UnloadImageColors(starsColors);
raylib.ShowCursor();
raylib.CloseWindow();

cruntime.free(precalcValues);
cruntime.free(pixels);

//string showStr = "Best innerloop time: " + debugBestTicks + "ms";
//raylib.TraceLog(3, showStr);
