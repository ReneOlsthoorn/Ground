//Plasma example.
//https://lodev.org/cgtutor/plasma.html

#template raylib

#define palettesize 256

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt


int frameCount = 0;
u32[SCREEN_WIDTH,SCREEN_HEIGHT] plasma = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * sizeof(u32));
bool recalcPlasma = true;
u32[palettesize] palette = [];


raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Colorcycling plasma");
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

for (int i = 0; i < palettesize; i++) {
	ColorRGB color;

	/*
    color.red = 128.0 + (127.0 * cruntime.sin(validRadian(6.283185307 * (i / 64.0))));
    color.green = 128.0 + (127.0 * cruntime.sin(validRadian(6.283185307 * (i / 512.0))));
    color.blue = 0;
	*/

    color.red = 128.0 + (127.0 * cruntime.sin(validRadian(MATH_2PI * (i / 64.0))));
    color.green = 128.0 + (127.0 * cruntime.sin(validRadian(MATH_2PI * (i / 128.0))));
    color.blue = 128.0 + (127.0 * cruntime.sin(validRadian(MATH_2PI * (i / 256.0))));
    palette[i] = color.ToInteger();
}

function Innerloop() {
	for (int y = 0; y < SCREEN_HEIGHT; y++) {
		for (int x = 0; x < SCREEN_WIDTH; x++) {
			u32 pixelColor = plasma[x, y];

			if (recalcPlasma == true) {
				//pixelColor = 128.0 + (127.0 * cruntime.sin(x / 32.0));
				//pixelColor = 128.0 + (127.0 * cruntime.sin((x+y) / 64.0));
				//pixelColor = 128.0 + (127.0 * cruntime.sin(gc.sqrt((x - SCREEN_WIDTH / 2.0) * (x - SCREEN_WIDTH / 2.0) + (y - SCREEN_HEIGHT / 2.0) * (y - SCREEN_HEIGHT / 2.0)) / 64.0));
				//pixelColor = (128.0 + (127.0 * cruntime.sin(x / 64.0)) + 128.0 + (127.0 * cruntime.sin(y / 64.0))) / 2;
				/*
				pixelColor = (128.0 + (127.0 * cruntime.sin(x / 128.0)) +
						 128.0 + (127.0 * cruntime.sin(y / 64.0)) + 
						 128.0 + (127.0 * cruntime.sin((x + y) / 128.0)) + 
						 128.0 + (127.0 * cruntime.sin(gc.sqrt(x * x + y * y) / 64.0))
						 ) / 4;
				*/

				pixelColor = (128.0 + (127.0 * cruntime.sin(x / 64.0)) +
						 128.0 + (127.0 * cruntime.sin(y / 128.0)) + 
						 128.0 + (127.0 * cruntime.sin(gc.sqrt((x - SCREEN_WIDTH / 2.0) * (x - SCREEN_WIDTH / 2.0) + (y - SCREEN_HEIGHT / 2.0) * (y - SCREEN_HEIGHT / 2.0)) / 32.0)) + 
						 128.0 + (127.0 * cruntime.sin(gc.sqrt(x * x + y * y) / 128.0))
						 ) / 4;

				plasma[x,y] = pixelColor;
			}

			pixels[x, y] = palette[ (pixelColor + frameCount) % palettesize ];
		}
	}
	recalcPlasma = false;
}


while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	Innerloop();
	raylib.UpdateTexture(texture, pixels);

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
	raylib.EndDrawing();

	frameCount++;
}

raylib.UnloadTexture(texture);
raylib.CloseWindow();
cruntime.free(plasma);
cruntime.free(pixels);

