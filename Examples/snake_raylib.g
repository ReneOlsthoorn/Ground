
//https://www.codewithfaraz.com/c/94/how-to-create-snake-game-in-c-programming-step-by-step-guide

#template raylib

#define GRID_ELEMENTS_X 40
#define GRID_ELEMENTS_Y 23
#define GRID_ELEMENT_PIXELS 24
#define GRID_ELEMENT_PIXELS_KERN 22
#define GRID_POSY_OFFSET 4
#define KEYSTROKE_LEFT 1
#define KEYSTROKE_RIGHT 2
#define KEYSTROKE_UP 3
#define KEYSTROKE_DOWN 4
#define MAX_KSTACK 4

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

dll raylib function LoadFileData(string fileName, ptr dataSize) : ptr;
dll raylib function UnloadFileData(ptr data);
dll raylib function LoadMusicStreamFromMemory(string fileType, ptr data, int dataSize) : raylib_Music;


int[GRID_ELEMENTS_X, GRID_ELEMENTS_Y] board = [ ] asm;
int[128] snakeX = [] asm;
int[128] snakeY = [] asm;
int snakeLength = 3;
int dx;		// x-delta for each move of the snake.
int dy;     // y-delta
int foodX = -1;
int foodY = -1;
int waitCount = 10;		    // nr frames to wait before moving the snake
string gameStatus = "intro screen";    // "intro screen", "game running", "game over", "game finished"
int frameCount = 0;
u32[6] fgColorList = [ 0xff7C7D7D, 0xff00ffff, 0xffffffff, 0xffff00ff, 0xffffff00, 0xffffffff ];    // Raylib colors are 0xAABBGGRR.
u32[6] bgColorList = [ 0xffBBBBBB, 0xff00ffff, 0xffbbbbbb, 0xffff00ff, 0xff2DE9FE, 0xffffffff ];
int[6] keyboardStack = [ ] asm;
int keyboardStackNeedle = 0;
u32 seedRandom = 5;


raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Snake");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();


function writeCentered(int y, string text) {
	int x = (SCREEN_WIDTH - raylib.MeasureText(text, 40)) / 2;
	raylib.DrawText(text, x+3, y+3, 40, COLOR_BLACK);
	raylib.DrawText(text, x, y, 40, 0xff00ffff);
}

function msys_frand(u32* seed) : int
{
	seed[0] = seed[0] * 0x343FD + 0x269EC3;
	u32 a = (seed[0] >> 16) & 32767;
	return a;
}

raylib_Wave wavePowerup = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/powerup.wav");
raylib_Sound soundPowerup = raylib.LoadSoundFromWave(wavePowerup);
raylib.UnloadWave(wavePowerup);
function playSound() { raylib.PlaySound(soundPowerup); }

function GenerateFood() {
	bool keepLooping = true;
	while (keepLooping) {
		foodX = (msys_frand(&seedRandom) % (GRID_ELEMENTS_X-2)) + 1;   // food on the edges is not fun.
		foodY = (msys_frand(&seedRandom) % (GRID_ELEMENTS_Y-2)) + 1;
		if (board[foodX, foodY] == 0) { keepLooping = false; }
	}
}


function DrawGridElement(int x, int y, int shape) {
	int posX = x * GRID_ELEMENT_PIXELS;
	int posY = (y * GRID_ELEMENT_PIXELS) + GRID_POSY_OFFSET;

	raylib.DrawRectangle(posX, posY, GRID_ELEMENT_PIXELS, GRID_ELEMENT_PIXELS, bgColorList[shape]);
	raylib.DrawRectangle(posX+1, posY+1, GRID_ELEMENT_PIXELS_KERN, GRID_ELEMENT_PIXELS_KERN, fgColorList[shape]);
}


function FillHorizontal(int y, int nrLines, u32 color) {
	raylib.DrawRectangle(0, y, SCREEN_WIDTH, nrLines, color);
}


function DrawBoard() {
	FillHorizontal(0, 3, fgColorList[0]);
	FillHorizontal(3, 1, bgColorList[0]);
	for (y in 0 ..< GRID_ELEMENTS_Y) {
		for (x in 0 ..< GRID_ELEMENTS_X) {
			DrawGridElement(x,y, board[x,y]);
		}
	}
	FillHorizontal(SCREEN_HEIGHT-4, 1, bgColorList[0]);
	FillHorizontal(SCREEN_HEIGHT-3, 3, fgColorList[0]);
}


function UpdateBoard() {
	for (y in 0 ..< GRID_ELEMENTS_Y) {
		for (x in 0 ..< GRID_ELEMENTS_X) {
			board[x,y] = 0;
		}
	}
	for (i in 0..< snakeLength) {
        board[snakeX[i], snakeY[i]] = 1;
    }
	if not (foodX == -1 and foodY == -1) {
		board[foodX, foodY] = 2;
	}
}


function CheckEatingFood() {
    if (snakeX[0] == foodX && snakeY[0] == foodY) {
		snakeX[snakeLength] = snakeX[snakeLength-1];
		snakeY[snakeLength] = snakeY[snakeLength-1];
		playSound();
        snakeLength = snakeLength + 1;
		if (snakeLength == 100) { gameStatus = "game finished"; foodX = -1; foodY = -1; return; }
		if (snakeLength % 12 == 0) { if (waitCount > 4) { waitCount = waitCount - 1; } }
        GenerateFood();
    }
}

function CheckCollision(int newX, int newY) : int {
    if (newX < 0 or newX >= GRID_ELEMENTS_X or newY < 0 or newY >= GRID_ELEMENTS_Y) {
        return 1;      // The wall is undefeated.
    }
    for (int i = 1; i < (snakeLength-1); i++) {
        if (newX == snakeX[i] and newY == snakeY[i]) {
            return 2;  // Snake bites itself.
        }
    }
	return 0;
}


function CheckChangeDirection() {
	if (keyboardStackNeedle == 0) { return; }

	int gewensteRichting = keyboardStack[0];
	if (gewensteRichting == KEYSTROKE_LEFT)  { if not (dx == 1 and dy == 0) { dx = -1; dy = 0; } }
	if (gewensteRichting == KEYSTROKE_RIGHT) { if not (dx == -1 and dy == 0) { dx = 1; dy = 0; } }
	if (gewensteRichting == KEYSTROKE_UP)    { if not (dy == 1 and dx == 0) { dy = -1; dx = 0; } }
	if (gewensteRichting == KEYSTROKE_DOWN)  { if not (dy == -1 and dx == 0) { dy = 1; dx = 0; } }

	for (i in 1..keyboardStackNeedle) {
		keyboardStack[i-1] = keyboardStack[i];
	}
	keyboardStackNeedle = keyboardStackNeedle - 1;
}


function MoveSnake() {
	if (frameCount % waitCount != 0) { return; }

	CheckChangeDirection();

	int newX = snakeX[0] + dx;
	int newY = snakeY[0] + dy;

	int collision = CheckCollision(newX, newY);
	if (collision > 0) { gameStatus = "game over"; return; }

    for (int i = snakeLength - 1; i > 0; i--) {
        snakeX[i] = snakeX[i - 1];
        snakeY[i] = snakeY[i - 1];
    }

    snakeX[0] = newX;
    snakeY[0] = newY;

	CheckEatingFood();
}


function IntroScreenInformation() {
	writeCentered(150, "Feed the Snake 100 meals!");
	writeCentered(210, "Use cursor keys to steer.");
	writeCentered(270, "Press [space] to start.");
}

function GameOverInformation() {
	writeCentered(150, "*** Game over ***");
	writeCentered(210, "Do not let the Snake bite");
	writeCentered(270, "itself or hit a wall!");
	writeCentered(330, "The Snake size was " + snakeLength + ".");
	writeCentered(390, "Press [space] to restart");
}

function GameFinishedInformation() {
	writeCentered(150, "***  Game Completed! ***");
	writeCentered(210, "Finally after 100 meals,");
	writeCentered(270, "the Snake is satisfied!");
	writeCentered(390, "Press [space] to restart.");
}


function RestartGame() {
	gameStatus = "game running";
	waitCount = 10;
	dx = 1;
	dy = 0;
	snakeLength = 3;
	for (i in 0..< snakeLength) { snakeX[i] = 5-i; snakeY[i] = 10; }
	UpdateBoard();
	GenerateFood();
}
RestartGame();
gameStatus = "intro screen";

// Raylib only sees the end of a .mod song when the last pattern plays until row 63. This song never ends: its last
// row jumps back to position 2, so LoadMusicStream() would search for the end forever.
// We remove that jump and write the repeating part (position 2 to 14) three times in the pattern table. The music
// stays the same for 5 minutes. After that the song starts again, including the two patterns of the intro.
i32 modSize = 0;
byte* modData = raylib.LoadFileData(GC_CurrentExeDir + "/sound/mod/pyramide.mod", &modSize);
if (modData != null) {
	for (i in 15..< 41)
		modData[952 + i] = modData[952 + i - 13];    // 952 = start of the pattern table
	modData[950] = 41;                               // 950 = number of positions in the song
	int lastRow = 1084 + (63*16);                    // 1084 = start of pattern 0, the last pattern of the song
	modData[lastRow + 2] = modData[lastRow + 2] & 0xf0;    // the lower 4 bits are the effect
	modData[lastRow + 3] = 0;
}
raylib_Music music = raylib.LoadMusicStreamFromMemory(".mod", modData, modSize);
raylib.UnloadFileData(modData);
raylib.PlayMusicStream(music);

function PushKeystroke(int keystroke) {
	keyboardStack[keyboardStackNeedle] = keystroke;
	if (keyboardStackNeedle < MAX_KSTACK)
		keyboardStackNeedle++;
}

//   MAINLOOP
while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	if (raylib.IsKeyPressed(KEY_LEFT))  { PushKeystroke(KEYSTROKE_LEFT); }
	if (raylib.IsKeyPressed(KEY_RIGHT)) { PushKeystroke(KEYSTROKE_RIGHT); }
	if (raylib.IsKeyPressed(KEY_UP))    { PushKeystroke(KEYSTROKE_UP); }
	if (raylib.IsKeyPressed(KEY_DOWN))  { PushKeystroke(KEYSTROKE_DOWN); }
	if (raylib.IsKeyPressed(' ')) {
		if (gameStatus == "intro screen")
			gameStatus = "game running";
		else if (gameStatus != "game running")
			RestartGame();
	}

	if (gameStatus == "game running") { MoveSnake(); }

	UpdateBoard();

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	DrawBoard();

	if (gameStatus == "intro screen")
		IntroScreenInformation();
	else if (gameStatus == "game over")
		GameOverInformation();
	else if (gameStatus == "game finished")
		GameFinishedInformation();

	raylib.EndDrawing();
	frameCount++;
}

raylib.UnloadSound(soundPowerup);
raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.ShowCursor();
raylib.CloseWindow();
