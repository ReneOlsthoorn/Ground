//Mode7 example. See here the proof that depth is a division.
//This version is not optimized. The innerloop runs in 5ms on my PC.  See mode7_optimized1_raylib.g to see how each statement in the innerloop can be replaced by x86-64.

#template raylib

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt


#define MAP_SIZE 1024

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Mode 7");
raylib.SetTargetFPS(60);

int frameCount = 0;
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);
float fWorldX = 132.8;
float fWorldY = 651.5;
float fWorldAngle = MATH_PI / 2.0;
float fNear = MAP_SIZE * 0.025;
float fFar = MAP_SIZE * 0.60;
float fFoVHalf = MATH_PI / 4.0;		// 180 degrees divided by four = 45 degrees. De FOV = 90, so start = -45 degrees, end = +45 degrees.
float space_y = 100.0;
float scale_y = 200.0;
int horizon = 15;
int loopStartTicks = 0;
int debugBestTicks = 0xffff;
asm data {racetrack_p dq 0}


raylib_Image mapImage = raylib.LoadImage(GC_CurrentExeDir + "/image/playfield1024.png");
if (mapImage.data == null) {
	while (!raylib.WindowShouldClose()) {
		raylib.BeginDrawing();
		raylib.ClearBackground(COLOR_WHITE);
		raylib.DrawText("The image file cannot be found!", 20, 20, 30, COLOR_BLACK);
		raylib.EndDrawing();
	}
	raylib.CloseWindow();
	return;
}
// The png has a palette. LoadImageColors converts it to 32-bit pixels. Raylib colors are 0xAABBGGRR.
ptr mapColors = raylib.LoadImageColors(mapImage);
raylib.UnloadImage(mapImage);
g.[racetrack_p] = mapColors;
u32[MAP_SIZE, MAP_SIZE] racetrack = g.[racetrack_p];

// The screen is drawn in the pixels array, which is copied to this texture every frame.
g.[pixels_p] = pixels;
raylib_Image screenImage;
screenImage.data = pixels;
screenImage.width = SCREEN_WIDTH;
screenImage.height = SCREEN_HEIGHT;
screenImage.mipmaps = 1;
screenImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D texture = raylib.LoadTextureFromImage(screenImage);


function Innerloop() {
	for (y in 0 ..< SCREEN_HEIGHT) {
		float distance = space_y * scale_y / (y + horizon);
		float fStartX = fWorldX + (cruntime.cos(fWorldAngle + fFoVHalf) * distance);
		float fStartY = fWorldY - (cruntime.sin(fWorldAngle + fFoVHalf) * distance);
		float fEndX = fWorldX + (cruntime.cos(fWorldAngle - fFoVHalf) * distance);
		float fEndY = fWorldY - (cruntime.sin(fWorldAngle - fFoVHalf) * distance);

		for (x in 0 ..< SCREEN_WIDTH) {
			float fSampleWidth = x / SCREEN_WIDTH_F;
			float fSampleX = fStartX + ((fEndX - fStartX) * fSampleWidth);
			float fSampleY = fStartY + ((fEndY - fStartY) * fSampleWidth);
			int iSampleX = fSampleX;
			int iSampleY = fSampleY;

			u32 pixelColor = 0xff000000;
			if ((iSampleX >= 0) and (iSampleX < MAP_SIZE) and (iSampleY >= 0) and (iSampleY < MAP_SIZE)) {
				pixelColor = racetrack[iSampleX, iSampleY];
			}
			pixels[x, y] = pixelColor;
		}
	}
}


while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	loopStartTicks = raylib.GetTime() * 1000.0;

	Innerloop();

	int currentTicks = (raylib.GetTime() * 1000.0) - loopStartTicks;
	if (currentTicks < debugBestTicks and currentTicks != 0)
		debugBestTicks = currentTicks;

	raylib.UpdateTexture(texture, pixels);

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
	raylib.EndDrawing();

	frameCount++;
	fWorldY = fWorldY - 0.3;
	fWorldAngle = fWorldAngle - 0.001;

	if (frameCount > 1000) {
		fWorldAngle = MATH_PI / 2.0;
		fWorldY = 551.5;
		frameCount = 1;
	}
}

raylib.UnloadTexture(texture);
raylib.UnloadImageColors(mapColors);
raylib.CloseWindow();
cruntime.free(pixels);

//string showStr = "Best innerloop time: " + debugBestTicks + "ms";
//raylib.TraceLog(3, showStr);
