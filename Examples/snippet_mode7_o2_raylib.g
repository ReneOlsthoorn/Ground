//Mode7 example. See here the proof that depth is a division and that some statements in the innerloop code can be replaced by x86-64.
//This version is optimized. The innerloop runs in 2ms on my PC.

#template raylib

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt

#define MAP_SIZE 1024

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Mode 7 optimized on 2 threads");
raylib.SetTargetFPS(60);

int frameCount = 0;
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);
bool StatusRunning = true;
bool thread2Busy = false;
int nMapSize = 1024;
float fWorldX = 132.8;
float fWorldY = 651.5;
float fWorldAngle = 3.141592 / 2.0;		// pi/2
float fNear = nMapSize * 0.025;
float fFar = nMapSize * 0.60;
float fFoVHalf = 3.141592 / 4.0;		// 180 degrees divided by four = 45 degrees. De FOV = 90, so start = -45 degrees, end = +45 degrees.
float space_y = 100.0;
float scale_y = 200.0;
int horizon = 15;
float float_ScreenDIMx = 960.0;		// this literal creates the f64_960 constant, which is used in the assembly.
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


function Innerloop(int pStartY, int pEndY, ptr myPixel_p) {
	for (int y = pStartY; y < pEndY; y++) {
		float distance = space_y * scale_y / (y + horizon);
		float fStartX = fWorldX + (cruntime.cos(fWorldAngle + fFoVHalf) * distance);
		float fStartY = fWorldY - (cruntime.sin(fWorldAngle + fFoVHalf) * distance);
		float fEndX = fWorldX + (cruntime.cos(fWorldAngle - fFoVHalf) * distance);
		float fEndY = fWorldY - (cruntime.sin(fWorldAngle - fFoVHalf) * distance);

		for (int x = 0; x < SCREEN_WIDTH; x++) {

			//float fSampleWidth = x / SCREEN_WIDTH_F;
			float fSampleWidth;
			asm {
				mov	rax, [x@Innerloop]
				cvtsi2sd xmm0, rax
				movq  xmm1, qword [f64_960]
				divsd xmm0, xmm1
				movq [fSampleWidth@Innerloop], xmm0
			}

			//float fSampleX = fStartX + ((fEndX - fStartX) * fSampleWidth);
			float fSampleX;
			asm {
				movq xmm2, [fStartX@Innerloop]
				movq xmm1, [fEndX@Innerloop]
				subsd xmm1, xmm2
				movq xmm0, [fSampleWidth@Innerloop]
				mulsd xmm0, xmm1
				addsd xmm0, xmm2
				movq [fSampleX@Innerloop], xmm0
			}

			//float fSampleY = fStartY + ((fEndY - fStartY) * fSampleWidth);
			float fSampleY;
			asm {
				movq xmm2, [fStartY@Innerloop]
				movq xmm1, [fEndY@Innerloop]
				subsd xmm1, xmm2
				movq xmm0, [fSampleWidth@Innerloop]
				mulsd xmm0, xmm1
				addsd xmm0, xmm2
				movq [fSampleY@Innerloop], xmm0
			}

			int iSampleX = fSampleX;
			int iSampleY = fSampleY;
			u32 pixelColor = 0xff000000;

			//if ((iSampleX >= 0) and (iSampleX < 1024) and (iSampleY >= 0) and (iSampleY < 1024)) {
			//	pixelColor = racetrack[iSampleX, iSampleY];
			//}
			asm {
				mov	edx, [pixelColor@Innerloop]
				mov	rax, [iSampleX@Innerloop]
				cmp	rax, 0
				jl	.pixelColorExit
				cmp	rax, 1024
				jge	.pixelColorExit
				mov	rax, [iSampleY@Innerloop]
				cmp	rax, 0
				jl	.pixelColorExit
				cmp	rax, 1024
				jge	.pixelColorExit

				mov	rcx, [racetrack_p]
				mov	rax, [iSampleY@Innerloop]
				shl	rax, 10
				add rax, [iSampleX@Innerloop]
				mov	edx, [rcx+rax*4]
.pixelColorExit:
				mov	[pixelColor@Innerloop], edx
			}

			//pixels[x, y] = pixelColor;
			asm {
				mov	edx, [pixelColor@Innerloop]
				mov rax, [myPixel_p@Innerloop]
				mov [rax], edx
				add	rax, 4
				mov	[myPixel_p@Innerloop], rax
			}
		}
	}
}

function Thread2() {
	while (StatusRunning) {
		if (thread2Busy) {
			int halfHeight = SCREEN_HEIGHT / 2;
			ptr threadPixel_p = g.[pixels_p]+(SCREEN_WIDTH * halfHeight * SCREEN_PIXELSIZE);
            Innerloop(halfHeight, SCREEN_HEIGHT, threadPixel_p);
			thread2Busy = false;
		}
	}
}


#windows  GC_CreateThread(Thread2);
#linux    GC_Clone(Thread2);

while (StatusRunning)
{
	loopStartTicks = raylib.GetTime() * 1000.0;

	// Thread2 calculates the lower half of the screen, while the main thread does the upper half.
	thread2Busy = true;
	Innerloop(0, SCREEN_HEIGHT / 2, g.[pixels_p]);
	while (thread2Busy) { }

	int currentTicks = (raylib.GetTime() * 1000.0) - loopStartTicks;
	if (currentTicks < debugBestTicks) {
		debugBestTicks = currentTicks;
	}

	raylib.UpdateTexture(texture, pixels);

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
	raylib.EndDrawing();

	frameCount++;
	fWorldY = fWorldY - 0.3;
	fWorldAngle = fWorldAngle - 0.001;

	if (frameCount > 1000) {
		fWorldAngle = 3.141592 / 2.0;
		fWorldY = 551.5;
		frameCount = 1;
	}

	StatusRunning = !raylib.WindowShouldClose();    // window closed or Escape pressed. This also stops Thread2.
}

raylib.UnloadTexture(texture);
raylib.UnloadImageColors(mapColors);
raylib.CloseWindow();
cruntime.free(pixels);

//string showStr = "Best innerloop time: " + debugBestTicks + "ms";
//raylib.TraceLog(3, showStr);
