
// This is the CPU version of the circles demo effect.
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
bool thread3Busy = false;

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Circles");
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
            DistanceCache[x,y] = gc.sqrt(dx*dx + dy*dy) * 0.25;
            AngleCache[x,y] = ArcTan2(dy, dx) * 2.0;
        }
    }
}

function Circle(float dist1, float time1, float angle1) : float {
    return cruntime.sin(dist1 / 4.0 + time1) + cruntime.sin(angle1 * 2.0 + time1);
}

function DrawPortion(int y) {
    u32* pixelPtr = pixels+(y*SCREEN_LINESIZE);

    for (x in 0..< SCREEN_WIDTH) {
        float pixelDistance = DistanceCache[x,y];
        float pixelAngle = AngleCache[x,y];
        int sinValue = (cruntime.sin(pixelDistance + time) + cruntime.sin(pixelAngle + time)) * 128.0;      // Using function is 2ms slower! Circle(pixelDistance, time, pixelAngle) * 128.0;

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
  cmp   rax, 0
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
            for (y in SCREEN_HEIGHT_D3 ..< (SCREEN_HEIGHT_D3*2))
                DrawPortion(y);
            thread2Busy = false;
        }
    }
}

function Thread3() {
    while (StatusRunning) {
        if (thread3Busy) {
            for (y in (SCREEN_HEIGHT_D3*2) ..< SCREEN_HEIGHT)
                DrawPortion(y);
            thread3Busy = false;
        }
    }
}

FillCaches();
#windows GC_CreateThread(Thread2);
#windows GC_CreateThread(Thread3);
#linux   GC_Clone(Thread2);
#linux   GC_Clone(Thread3);

while (StatusRunning)
{
    time = time + 0.10;
    if (time > MATH_2PI)
        time = time - MATH_2PI;

    // Each of the three threads draws one third of the screen. The main thread does the upper part.
    thread2Busy = true;
    thread3Busy = true;
    for (y in 0 ..< SCREEN_HEIGHT_D3)
        DrawPortion(y);
    while (thread2Busy) { }
    while (thread3Busy) { }

    raylib.UpdateTexture(texture, pixels);

    raylib.BeginDrawing();
    raylib.ClearBackground(COLOR_BLACK);
    raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
    raylib.EndDrawing();

    StatusRunning = !raylib.WindowShouldClose();    // window closed or Escape pressed. This also stops the other threads.
}

cruntime.free(DistanceCache);
cruntime.free(AngleCache);
raylib.UnloadTexture(texture);
raylib.ShowCursor();
raylib.CloseWindow();
cruntime.free(pixels);
