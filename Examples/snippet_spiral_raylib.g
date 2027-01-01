
// Inspiration: https://github.com/ivan-guerra/plasma

#template raylib

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt

float[SCREEN_WIDTH, SCREEN_HEIGHT] DistanceCache = cruntime.calloc(sizeof(float), SCREEN_WIDTH * SCREEN_HEIGHT);
float[SCREEN_WIDTH, SCREEN_HEIGHT] AngleCache = cruntime.calloc(sizeof(float), SCREEN_WIDTH * SCREEN_HEIGHT);
float time = 0.0;
bool StatusRunning = true;
bool thread2Busy = false;

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Spiral");
raylib.SetTargetFPS(60);
raylib.HideCursor();

// The effect is drawn in the pixels array, which is copied to this texture every frame.
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);

raylib_Image pixelsImage;
pixelsImage.data = pixels;
pixelsImage.width = SCREEN_WIDTH;
pixelsImage.height = SCREEN_HEIGHT;
pixelsImage.mipmaps = 1;
pixelsImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D texture = raylib.LoadTextureFromImage(pixelsImage);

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

function FillCaches() {
    for (y in 0..< SCREEN_HEIGHT) {
        float dy = y - SCREEN_HEIGHT_D2;
        for (x in 0..< SCREEN_WIDTH) {
            float dx = x - SCREEN_WIDTH_D2;
            DistanceCache[x,y] = gc.sqrt(dx*dx + dy*dy) * 0.05;
            AngleCache[x,y] = ArcTan2(dy, dx) * 3.0;
        }
    }
}

function DrawPortion(int y) {
    u32* pixelPtr = pixels+(y*SCREEN_LINESIZE);

    for (x in 0..< SCREEN_WIDTH) {
        float pixelDistance = DistanceCache[x,y];
        float pixelAngle = AngleCache[x,y];
        int sinValue = (cruntime.sin(pixelDistance + pixelAngle + time)) * 128.0;

        /*
        int amountPart = sinValue + 128;
        if (amountPart > 255)
            amountPart = 255;
        if (amountPart < 0)
            amountPart = 0;
        pixels[x,y] = 0xff000000 + (amountPart << 16) + (amountPart << 8) + amountPart;
        */
asm {
  push  rdi
  push  rdx
  mov   rdi, [pixelPtr@DrawPortion]
  mov   rax, [sinValue@DrawPortion]
  add   rax, 128
  cmp   rax, 255
  jle   .ceiling255
  mov   rax, 255
.ceiling255:
  cmp   rax, 128
  jge   .ceiling0
  mov   rax, 0
.ceiling0:
  mov   edx, eax
  shl   edx, 8
  or    eax, edx
  shl   edx, 8
  or    eax, edx
  or    eax, 0xff000000
  mov   [rdi], eax
  pop   rdx
  pop   rdi
}
        pixelPtr = pixelPtr + 4;
    }
}

function Thread2() {
    while (StatusRunning) {
        if (thread2Busy) {
            for (y in SCREEN_HEIGHT_D2 ..< SCREEN_HEIGHT)
                DrawPortion(y);
            thread2Busy = false;
        }
    }
}

FillCaches();
#windows GC_CreateThread(Thread2);
#linux   GC_Clone(Thread2);

while (StatusRunning)
{
    time = time + 0.15;
    if (time > MATH_2PI)
        time = time - MATH_2PI;

    // Thread2 draws the lower half of the screen, while the main thread does the upper half.
    thread2Busy = true;
    for (y in 0 ..< SCREEN_HEIGHT_D2)
        DrawPortion(y);
    while (thread2Busy) { }

    raylib.UpdateTexture(texture, pixels);

    raylib.BeginDrawing();
    raylib.ClearBackground(COLOR_BLACK);
    raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
    raylib.EndDrawing();

    StatusRunning = !raylib.WindowShouldClose();    // window closed or Escape pressed. This also stops the other thread.
}

cruntime.free(DistanceCache);
cruntime.free(AngleCache);
raylib.UnloadTexture(texture);
raylib.ShowCursor();
raylib.CloseWindow();
cruntime.free(pixels);
