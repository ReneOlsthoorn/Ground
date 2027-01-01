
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

function DrawFern() {
    float A;
    float B;
    float C;
    float D;
    float E;
    float F;
    float fx = 0.0;
    float fy = 0.0;

    for (i in 1 .. 150000) {
        float r = raylib.GetRandomValue(0, 32767) / 32768.0;    // From 0.0 up to 1.0
        if (r < 0.1) { A=0.0; B=0.0; C=0.0; D=0.16; E=0.0; F=0.0; }
        else if (r > 0.1 and r <= 0.86) { A=0.85; B=0.04; C=-0.04; D=0.85; E=0.0; F=1.6; }
        else if (r > 0.86 and r <= 0.93) { A=0.2; B=-0.26; C=0.23; D=0.22; E=0.0; F=1.6; }
        else if (r > 0.93) { A=-0.15; B=0.28; C=0.26; D=0.24; E=0.0; F=0.44; }

        float newx = (A*fx) + (B*fy) + E;
        float newy = (C*fx) + (D*fy) + F;
        fx = newx;
        fy = newy;
        pixels[600 + (96*fx), 680 - (65*fy)] = 0xff00cc00;    // Raylib colors are 0xAABBGGRR.
    }
}

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "BBC basic inspired Fern");
raylib.SetTargetFPS(60);
raylib.HideCursor();

// The fern is drawn once in the pixels array, which is then copied to a texture.
DrawFern();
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
