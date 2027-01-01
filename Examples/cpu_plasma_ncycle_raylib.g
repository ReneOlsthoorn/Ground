// Plasma without colorcycling.

#template raylib

#define palettesize 512
#define sinustablesize 16384

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt


class ColorRGB {
    int red;
    int green;
    int blue;
    function ToInteger() : int {    // Raylib colors are 0xAABBGGRR.
        return 0xff000000 + (this.blue << 16) + (this.green << 8) + this.red;
    }
}

function validRadian(float radian) : float {
	float valid = radian;
	while (valid >= MATH_2PI)
		valid = valid - MATH_2PI;
	return valid;
}

u32[palettesize] palette = [];
for (int i = 0; i < palettesize; i++) {
	ColorRGB color;
    color.red = 128.0 + (127.0 * cruntime.sin(validRadian(MATH_2PI * (i / 128.0))));
    color.green = 128.0 + (127.0 * cruntime.sin(validRadian(MATH_2PI * (i / 256.0))));
    color.blue = 128.0 + (127.0 * cruntime.sin(validRadian(MATH_2PI * (i / 512.0))));
    palette[i] = color.ToInteger();
}

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Plasma without colorcycling");
raylib.SetTargetFPS(60);

// The plasma is drawn in the pixels array, which is copied to this texture every frame.
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);
raylib_Image plasmaImage;
plasmaImage.data = pixels;
plasmaImage.width = SCREEN_WIDTH;
plasmaImage.height = SCREEN_HEIGHT;
plasmaImage.mipmaps = 1;
plasmaImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D texture = raylib.LoadTextureFromImage(plasmaImage);

int frameCount = 0;
bool StatusRunning = true;
bool thread2Busy = false;

int[] sinusTable = cruntime.malloc(sinustablesize * 8);  // values from 0 to 65536. Zero value = 32768
for (i in 0 ..< sinustablesize)
	sinusTable[i] = 32768.0 + (32768.0 * cruntime.sin((i / 16384.0) * MATH_2PI));

function Plasma_loop(int y) {
	for (int x = 0; x < SCREEN_WIDTH; x++) {
		int x2 = x + ((sinusTable[(y*80) % sinustablesize]) >> 8);
		int fx1 = (x2*19) + ((frameCount*13) % sinustablesize);
		int fx2 = (x2*8) + ((frameCount*48) % sinustablesize);
		int fy1 = (y*31) + ((frameCount*13) % sinustablesize);
		int fy2 = (y*16) + ((frameCount*48) % sinustablesize);
		int fx = sinusTable[fx1 % sinustablesize] + sinusTable[fx2 % sinustablesize];
		int fy = sinusTable[fy1 % sinustablesize] + sinusTable[fy2 % sinustablesize];

		fx = fx >> 9;  // 32768 down to palettesize
		fy = fy >> 9;

		pixels[x, y] = palette[ (fx + fy) % palettesize ];
	}
}

function Thread2() {
	while (StatusRunning) {
		if (thread2Busy) {
			for (int y = 0; y < SCREEN_HEIGHT >> 1; y++)
				Plasma_loop(y);

			thread2Busy = false;
		}
	}
}

#windows GC_CreateThread(Thread2);
#linux   GC_Clone(Thread2);

while (StatusRunning)
{
	// Thread2 calculates the upper half of the screen, while the main thread does the lower half.
	thread2Busy = true;
	for (int y = SCREEN_HEIGHT >> 1; y < SCREEN_HEIGHT; y++)
		Plasma_loop(y);
	while (thread2Busy) { }

	raylib.UpdateTexture(texture, pixels);

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
	raylib.EndDrawing();

	frameCount++;
	StatusRunning = !raylib.WindowShouldClose();    // window closed or Escape pressed. This also stops Thread2.
}

cruntime.free(sinusTable);
raylib.UnloadTexture(texture);
raylib.CloseWindow();
cruntime.free(pixels);

