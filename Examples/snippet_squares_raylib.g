
// Inspiration: https://www.bbcbasic.co.uk/bbcsdl/index.html

#template raylib

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt

u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);

function DrawSquares() {
    for (x in 0..< SCREEN_WIDTH) {
        for (y in 0..< SCREEN_HEIGHT) {
            int b = (x ^ y) & 0xff;
            pixels[x,y] = 0xff000000 + b + ((b >> 1) << 8) + ((0xff - b) << 16);
        }
    }
}

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "BBC basic inspired Squares");
raylib.SetTargetFPS(60);
raylib.HideCursor();

DrawSquares();
raylib_Image fernImage;
fernImage.data = pixels;
fernImage.width = SCREEN_WIDTH;
fernImage.height = SCREEN_HEIGHT;
fernImage.mipmaps = 1;
fernImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D texture = raylib.LoadTextureFromImage(fernImage);

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
    raylib.BeginDrawing();
    raylib.ClearBackground(COLOR_BLACK);
    raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
    raylib.EndDrawing();
}

raylib.UnloadTexture(texture);
raylib.ShowCursor();
raylib.CloseWindow();

cruntime.free(pixels);
