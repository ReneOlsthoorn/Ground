
#template raylib

#define BERTUS_WIDTH 24
#define BERTUS_WIDTH_D2 12
#define BERTUS_HEIGHT 32
#define PLATFORM_WIDTH 64
#define PLATFORM_WIDTH_D2 32
#define PLATFORM_HEIGHT 49
#define NR_PLATFORMS 12
#define PLATFORM_MARGIN_TOP 56
#define BERTUS_START_X 100
#define NUMBER_OF_STARS 700

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

dll raylib function LoadFileData(string fileName, ptr dataSize) : ptr;
dll raylib function UnloadFileData(ptr data);
dll raylib function LoadMusicStreamFromMemory(string fileType, ptr data, int dataSize) : raylib_Music;

int frameCount = 0;
int score = 0;
int[NR_PLATFORMS] platX = [] asm;
int[NR_PLATFORMS] platY = [] asm;
string gameStatus = "intro screen";    // "intro screen", "game running", "game over"

int SeedStarfield = 123123;
float[NUMBER_OF_STARS] star_x = []; //van -500 tot 500
float[NUMBER_OF_STARS] star_y = []; //van -500 tot 500
float[NUMBER_OF_STARS] star_z = []; //van 100 tot 1000
float[NUMBER_OF_STARS] star_zv = []; //speed: from .5 to 5
int bertusRandomSeed = 123123;
int x = BERTUS_START_X;
int y = 100;
int h = 200;
float dx = 0.0;
float dy = 0.0;

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Jump");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();

// Loading images...
raylib_Texture2D bertusTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/bertus24x32y.png");
raylib_Texture2D bertusJumpTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/bertus_jump24x32y.png");
raylib_Texture2D platformTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/platform64x49y.png");
if (bertusTexture.id == 0 or bertusJumpTexture.id == 0 or platformTexture.id == 0) {
	while (!raylib.WindowShouldClose()) {
		raylib.BeginDrawing();
		raylib.ClearBackground(COLOR_WHITE);
		raylib.DrawText("The image files cannot be found!", 20, 20, 30, COLOR_BLACK);
		raylib.EndDrawing();
	}
	raylib.CloseAudioDevice();
	raylib.CloseWindow();
	return;
}

// Loading sounds...
raylib_Wave waveJump = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/jump.wav");
raylib_Sound soundJump = raylib.LoadSoundFromWave(waveJump);
raylib.UnloadWave(waveJump);
raylib_Wave waveFall = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/fall.wav");
raylib_Sound soundFall = raylib.LoadSoundFromWave(waveFall);
raylib.UnloadWave(waveFall);
function playJump() { raylib.PlaySound(soundJump); }
function playFall() { raylib.PlaySound(soundFall); }

function writeText(int x, int y, int fontSize, string text) {
	raylib.DrawText(text, x+2, y+2, fontSize, COLOR_BLACK);
	raylib.DrawText(text, x, y, fontSize, 0xff00ffff);    // Raylib colors are 0xAABBGGRR.
}

function writeCentered(int y, string text) {
	int textWidth = raylib.MeasureText(text, 30);
	writeText((SCREEN_WIDTH - textWidth) / 2, y, 30, text);
}

// The same random numbers as SDL_rand_bits_r() gives.
function randomBits(int* seed) : int {
	seed[0] = (seed[0] * 0xff1cd035) + 5;
	return (seed[0] >> 32) & 0xffffffff;
}

// From 0.0 up to 1.0
function randomFloat(int* seed) : float {
	return (randomBits(seed) >> 8) / 16777216.0;
}

// From 0 up to n-1
function randomNumber(int* seed, int n) : int {
	return (randomBits(seed) * n) >> 32;
}

function InitStarField()
{
	for (i in 0 ..< NUMBER_OF_STARS)
	{
		float starX = (randomFloat(&SeedStarfield) - 0.5) * 100.0;
		float starY = (randomFloat(&SeedStarfield) - 0.5) * 100.0;
		float starZ = (randomFloat(&SeedStarfield) * 900.0) + 100.0;
		float starZV = (randomFloat(&SeedStarfield) * 4.5) + 0.5;
		star_x[i] = starX;
		star_y[i] = starY;
		star_z[i] = starZ;
		star_zv[i] = starZV;
	}
}
InitStarField();

function StarField()
{
	for (i in 0 ..< NUMBER_OF_STARS)
	{
		star_z[i] = star_z[i] - star_zv[i];
		int x = ((star_x[i] / star_z[i]) * 6000.0) + SCREEN_WIDTH_D2_F;
		int y = ((star_y[i] / star_z[i]) * 4000.0) + SCREEN_HEIGHT_D2_F;
		bool isOutside = (x > SCREEN_WIDTH-5) or (x < 5) or (y > SCREEN_HEIGHT-5) or (y < 5);

		int brightness = 255 - (star_z[i] * 0.255);
		u32 pixelColor = 0xff000000 or brightness or brightness << 8 or brightness << 16;
		if not (isOutside)
			raylib.DrawRectangle(x, y, 2, 2, pixelColor);

		if (isOutside or (star_z[i] < 0.0))
		{
			float starX = (randomFloat(&SeedStarfield) - 0.5) * 100.0;
			float starY = (randomFloat(&SeedStarfield) - 0.5) * 100.0;
			float starZ = (randomFloat(&SeedStarfield) + 0.1) * 900.0;
			star_x[i] = starX;
			star_y[i] = starY;
			star_z[i] = starZ;
		}
	}
}

function PrintScore() {
	writeText(7, 7, 20, "Score: " + score);
}

function RestartGame() {
	bertusRandomSeed = 123123;
	score = 0;
	x = BERTUS_START_X;
	y = 100;
	h = 200;
	dx = 0.0;
	dy = 0.0;
	gameStatus = "game running";
	for (i in 0 ..< NR_PLATFORMS) {
		platX[i] = randomNumber(&bertusRandomSeed, SCREEN_WIDTH + 150);
		platY[i] = SCREEN_HEIGHT - ((i+1) * PLATFORM_MARGIN_TOP);

		// This is the start platform where Bertus is jumping on.
		if (i == 0)
			platX[i] = BERTUS_START_X - PLATFORM_WIDTH_D2 + BERTUS_WIDTH_D2;
	}
}

function IntroScreenInformation() {
	writeCentered(200, "Make Bertus jump on the platforms!");
	writeCentered(240, "Use cursor keys to steer.");
	writeCentered(280, "Press [space] to start.");
}

function GameOverInformation() {
	writeCentered(180, "*** Game over ***");
	writeCentered(220, "Bertus lost his Ground!");
	writeCentered(260, "Your score was " + score + ".");
	writeCentered(300, "Press [space] to restart.");
}

raylib_Rectangle srcRect = raylib_Rectangle(0.0f, 0.0f, 24.0f, 32.0f);
raylib_Rectangle destRect = raylib_Rectangle(0.0f, 0.0f, 24.0f, 32.0f);
raylib_Vector2 origin = raylib_Vector2(12.0f, 16.0f);

function DrawBertus(int x, int y, raylib_Texture2D theUsedTexture, float rotation) {
	// Raylib places the origin (the middle of Bertus) at the x and y of destRect, and also rotates around it.
	destRect.x = x + 12;
	destRect.y = y + 16;
	raylib.DrawTexturePro(theUsedTexture, srcRect, destRect, origin, rotation, COLOR_WHITE);
}

// Raylib only sees the end of a .mod song when the last pattern plays until row 63. The last pattern of this song (46)
// stops at row 31 with a pattern break, so LoadMusicStream() would search for the end forever.
// We move its 32 rows to the end of the pattern (rows 32 to 63) and let the pattern before it (45) jump there. Only
// row 61 of pattern 45 has room for that jump, so its rows 62 and 63 are copied too. The music stays the same.
i32 modSize = 0;
byte* modData = raylib.LoadFileData(GC_CurrentExeDir + "/sound/mod/musiklinjen.mod", &modSize);
if (modData != null) {
	int pattern45 = 1084 + (45 * 1024);    // 1084 = size of the header, 1024 = size of a pattern
	int pattern46 = 1084 + (46 * 1024);
	for (i in 0..< 512)                    // 32 rows of 16 bytes
		modData[pattern46 + (32*16) + i] = modData[pattern46 + i];
	for (i in 0..< 32)
		modData[pattern46 + (30*16) + i] = modData[pattern45 + (62*16) + i];
	modData[pattern46 + (63*16) + 14] = 0;       // row 63: no pattern break
	modData[pattern45 + (61*16) + 2] = 0x0d;     // row 61: pattern break to row 30
	modData[pattern45 + (61*16) + 3] = 0x30;
}
raylib_Music music = raylib.LoadMusicStreamFromMemory(".mod", modData, modSize);
raylib.UnloadFileData(modData);
raylib.PlayMusicStream(music);

RestartGame();
gameStatus = "intro screen";

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	if (raylib.IsKeyPressed(' ')) {
		if (gameStatus == "intro screen")
			gameStatus = "game running";
		else if (gameStatus == "game over")
			RestartGame();
	}

	if (raylib.IsKeyDown(KEY_LEFT))  { x = x - 4; }
	if (raylib.IsKeyDown(KEY_RIGHT)) { x = x + 4; }

	if (gameStatus == "game running") {
		dy = dy + 0.2;
		y = y + dy;
		if (y > SCREEN_HEIGHT) {
			playFall();
			gameStatus = "game over";
		}
		if (y < h) {
			y = h;
			for (i in 0 ..< NR_PLATFORMS) {
				platY[i] = platY[i] - dy;
				score = score - (dy / 10);
				if (platY[i] > SCREEN_HEIGHT) {
					platY[i] = platY[i] - (SCREEN_HEIGHT + 2 * PLATFORM_MARGIN_TOP);
					platX[i] = randomNumber(&bertusRandomSeed, SCREEN_WIDTH + 150);
				}
			}
		}

		if (x < -BERTUS_WIDTH_D2)
			x = x + SCREEN_WIDTH;
		else if (x > ((SCREEN_WIDTH-1) - BERTUS_WIDTH_D2))
			x = x - SCREEN_WIDTH;

		for (i in 0 ..< NR_PLATFORMS) {
			if ((x > platX[i]-BERTUS_WIDTH) and (x < platX[i]+PLATFORM_WIDTH) and (y > platY[i]-BERTUS_HEIGHT) and (y < platY[i]+PLATFORM_HEIGHT-BERTUS_HEIGHT) and (dy > 0.0)) {
				playJump();
				dy = -10.5;
			}
		}
	}

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	StarField();

	if (gameStatus == "game running") {
		for (i in 0 ..< NR_PLATFORMS) {
			if ((platX[i] < SCREEN_WIDTH - PLATFORM_WIDTH) and (platY[i] >= -PLATFORM_HEIGHT)) {
				raylib.DrawTexture(platformTexture, platX[i], platY[i], COLOR_WHITE);
			}
		}

		raylib_Texture2D usedBertusTexture = bertusTexture;
		if (dy < -7.0)
			usedBertusTexture = bertusJumpTexture;

		DrawBertus(x, y, usedBertusTexture, 0.0);

		// When Bertus is at the edge of the screen, he must be painted twice, once half on the left, once half on the right of the screen.
		int secondDraw = 0;
		if (x > ((SCREEN_WIDTH-1) - BERTUS_WIDTH)) secondDraw = x-SCREEN_WIDTH;
		if ((x > -BERTUS_WIDTH_D2) and (x < 0)) secondDraw = x+SCREEN_WIDTH;
		if not (secondDraw == 0)
			DrawBertus(secondDraw, y, usedBertusTexture, 0.0);

		PrintScore();
	}

	if (gameStatus == "intro screen") {
		DrawBertus(315, 155, bertusTexture, 0.0);
		IntroScreenInformation();
	} else if (gameStatus == "game over") {
		DrawBertus(280, 170, bertusTexture, 180.0);
		GameOverInformation();
	}

	raylib.EndDrawing();
	frameCount++;
}

raylib.UnloadSound(soundJump);
raylib.UnloadSound(soundFall);
raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.UnloadTexture(bertusTexture);
raylib.UnloadTexture(bertusJumpTexture);
raylib.UnloadTexture(platformTexture);
raylib.ShowCursor();
raylib.CloseWindow();
