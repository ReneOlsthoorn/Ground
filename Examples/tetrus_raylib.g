
#template raylib

#define GRID_ELEMENTS_X 10
#define GRID_ELEMENTS_Y 19
#define GRID_ELEMENT_PIXELS 24
#define GRID_ELEMENT_PIXELS_KERN 22
#define GRID_POSY_OFFSET 52
#define KEYSTROKE_LEFT 1
#define KEYSTROKE_RIGHT 2
#define KEYSTROKE_UP 3
#define KEYSTROKE_SPACE 4
#define MAX_KSTACK 4

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

dll raylib function IsKeyReleased(int key) : bool;

//   The x,y of every point of every puzzle figure. The first 4 are the initial shape, the others are the rotated variants.
int[32,7] figures = [
    4,1, 5,1, 4,2, 5,2,  4,1, 5,1, 4,2, 5,2,  4,1, 5,1, 4,2, 5,2,  4,1, 5,1, 4,2, 5,2,  // O
    3,1, 4,1, 5,1, 6,1,  4,0, 4,1, 4,2, 4,3,  3,1, 4,1, 5,1, 6,1,  4,0, 4,1, 4,2, 4,3,  // I
    3,1, 4,1, 4,2, 5,2,  4,0, 4,1, 3,1, 3,2,  3,1, 4,1, 4,2, 5,2,  4,0, 4,1, 3,1, 3,2,  // Z
    4,1, 5,1, 3,2, 4,2,  4,1, 4,2, 3,1, 3,0,  4,1, 5,1, 3,2, 4,2,  4,1, 4,2, 3,1, 3,0,  // S
	3,1, 4,1, 5,1, 3,2,  4,0, 4,1, 3,0, 4,2,  5,0, 3,1, 4,1, 5,1,  4,0, 4,1, 4,2, 5,2,  // L
	3,1, 4,1, 5,1, 5,2,  4,0, 4,1, 3,2, 4,2,  3,0, 3,1, 4,1, 5,1,  4,0, 4,1, 4,2, 5,0,  // J
	3,1, 4,1, 5,1, 4,2,  4,0, 3,1, 4,1, 4,2,  4,0, 3,1, 4,1, 5,1,  4,0, 4,1, 5,1, 4,2   // T
] asm;

//   Colors of the figures. Raylib colors are $AABBGGRR.
u32[8] fgColorList = [ $FF3C3D3D, $FF923695, $FF4EF7FE, $FFFCE151, $FF1D3DEA, $FF3CAE79, $FF3194F6, $FFB96FF1 ];
u32[8] bgColorList = [ $FF7B7B7B, $FFBBBBBB, $FFBBBBBB, $FFBBBBBB, $FFBBBBBB, $FFBBBBBB, $FFBBBBBB, $FFBBBBBB ];


int[GRID_ELEMENTS_X, GRID_ELEMENTS_Y] board = [ ] asm;
string gameStatus = "intro screen";    // "intro screen", "game running", "game over", "game finished"
int frameCount = 0;
int waitCount = 30;			//after how many frames a game 'tick' will occur.
int framesWaited = 0;
int framesKeyRepeat = 0;
bool downPressedForThisPiece = false;
int[6] keyboardStack = [ ] asm;
int keyboardStackNeedle = 0;
bool keyHitThisFrame = false;
int activeFigureIndex;
int activeFigureColor = 0;
int activeFigureVertical = 0;
int activeFigureHorizontal = 0;
int dx = 0;
int rotateState = 0;  // 0,1,2,3
int rotateDelta = 0;
int linesToComplete = 30;
int linesDoneCounter = 0;
int gameTimeFrameStart;
int secondsGameTime;
int RandomSeed = 123123;
class Point {
	int x;
	int y;
}
Point[4] activeFigure = [];	//active figure on screen with 4 points.
Point[4] oldFigure = [];	//backup copy of figureActive when performing rotation, etc...


raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Tetrus");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();


raylib_Wave waveExplosion = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/explosion4.wav");
raylib_Sound soundExplosion = raylib.LoadSoundFromWave(waveExplosion);
raylib.UnloadWave(waveExplosion);
raylib_Wave waveDrop = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hit3.wav");
raylib_Sound soundDrop = raylib.LoadSoundFromWave(waveDrop);
raylib.UnloadWave(waveDrop);
raylib_Wave waveTurn = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/select.wav");
raylib_Sound soundTurn = raylib.LoadSoundFromWave(waveTurn);
raylib.UnloadWave(waveTurn);
function playSound() { raylib.PlaySound(soundExplosion); }
function playDrop() { raylib.PlaySound(soundDrop); }
function playTurn() { raylib.PlaySound(soundTurn); }

function writeText(int x, int y, string text) {
	raylib.DrawText(text, x+2, y+2, 30, COLOR_BLACK);
	raylib.DrawText(text, x, y, 30, $ff00ffff);
}

function writeCentered(int y, string text) {
	int textWidth = raylib.MeasureText(text, 30);
	writeText((SCREEN_WIDTH - textWidth) / 2, y, text);
}

// The same random numbers as SDL_rand_r() gives: from 0 up to n-1
function randomNumber(int n) : int {
	RandomSeed = (RandomSeed * $ff1cd035) + 5;
	int bits = (RandomSeed >> 32) & $ffffffff;
	return (bits * n) >> 32;
}


function DrawGridElement(int x, int y, int shape) {
	int spelVlakXOffset = (SCREEN_WIDTH - (GRID_ELEMENTS_X * GRID_ELEMENT_PIXELS)) / 2;
	int posX = (x * GRID_ELEMENT_PIXELS) + spelVlakXOffset;
	int posY = (y * GRID_ELEMENT_PIXELS) + GRID_POSY_OFFSET;

	raylib.DrawRectangle(posX, posY, GRID_ELEMENT_PIXELS, GRID_ELEMENT_PIXELS, bgColorList[shape]);
	raylib.DrawRectangle(posX+1, posY+1, GRID_ELEMENT_PIXELS_KERN, GRID_ELEMENT_PIXELS_KERN, fgColorList[shape]);
}


function DrawBoard() {
	for (i in 0 ..< 4)
		board[activeFigure[i].x, activeFigure[i].y] = activeFigureColor;

	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X)
			DrawGridElement(x,y, board[x,y]);

	for (i in 0 ..< 4)
		board[activeFigure[i].x, activeFigure[i].y] = 0;
}


function ClearBoard() {
	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X)
			board[x,y] = 0;
}


function CollisionStatus() : int {
	for (i in 0..< 4) {
		if (activeFigure[i].x < 0)
			return -1;
		if (activeFigure[i].x >= GRID_ELEMENTS_X)
			return -2;
		if (activeFigure[i].y >= GRID_ELEMENTS_Y)
			return -3;
		if (board[activeFigure[i].x, activeFigure[i].y] > 0)
			return -4;
	}
	return 1;
}


function CheckChangeDirection() {
	dx = 0;
	rotateDelta = 0;

	if (keyboardStackNeedle == 0) { return; }

	int gewensteRichting = keyboardStack[0];
	if (gewensteRichting == KEYSTROKE_LEFT)	 { dx = -1; }
	if (gewensteRichting == KEYSTROKE_RIGHT) { dx = 1; }
	if (gewensteRichting == KEYSTROKE_UP)    { rotateDelta = 1; playTurn(); }
	if (gewensteRichting == KEYSTROKE_SPACE) { rotateDelta = 1; playTurn(); }

	for (i in 1..keyboardStackNeedle) {
		keyboardStack[i-1] = keyboardStack[i];
	}
	keyboardStackNeedle = keyboardStackNeedle - 1;
}


function GenerateNewPiece() {
	int n = randomNumber(7);
	activeFigureIndex = n;
	activeFigureColor = n+1;
	activeFigureVertical = 0;
	activeFigureHorizontal = 0;
	rotateState = 0;

	for (i in 0 ..< 4) {
		activeFigure[i].x = figures[(i*2), n];
	    activeFigure[i].y = figures[(i*2)+1, n];
	}
}

int oldFigureHorizontal;
function CopyActiveToOld() {
	for (i in 0 ..< 4) {
		oldFigure[i].x = activeFigure[i].x;
		oldFigure[i].y = activeFigure[i].y;
	}
	oldFigureHorizontal = activeFigureHorizontal;
}
function CopyOldToActive() {
	for (i in 0 ..< 4) {
		activeFigure[i].x = oldFigure[i].x;
		activeFigure[i].y = oldFigure[i].y;
	}
	activeFigureHorizontal = oldFigureHorizontal;
}

function ChangeRotateState(int delta) {
	rotateState = rotateState + delta;
	if (rotateState > 3)
		rotateState = rotateState - 4;
	else if (rotateState < 0)
		rotateState = rotateState + 4;
}

function Rotate() {
	ChangeRotateState(1);
	if (activeFigureIndex == 0)
		return;
	CopyActiveToOld();
	for (i in 0 ..< 4) {
		activeFigure[i].x = figures[(rotateState*8)+(i*2), activeFigureIndex] + activeFigureHorizontal;
		activeFigure[i].y = figures[(rotateState*8)+(i*2)+1, activeFigureIndex] + activeFigureVertical;
	}
	int collStatus = CollisionStatus();
	if (collStatus < 0) {
		CopyOldToActive();
		ChangeRotateState(-1);
	}
}


function CheckLines() {
	// These loops will collapse all filled lines.
	// It does this by copying the entire field from bottom to top and
	// at the same time NOT lowering the destination counter when the entire line is occupied.
    int k = GRID_ELEMENTS_Y - 1;
	for (int y = GRID_ELEMENTS_Y - 1; y > 0; y--)
	{
		int count = 0;
		for (x in 0 ..< GRID_ELEMENTS_X) {
		    if (board[x,y] > 0)
				count++;
		    board[x,k] = board[x,y];
		}
		if (count < GRID_ELEMENTS_X)
			k--;
		else {
			linesDoneCounter = linesDoneCounter + 1;
			playSound();
			if (linesDoneCounter == linesToComplete) {
				gameStatus = "game finished";
				return;
			}				
		}
	}
}


function MovePiece() {
	CopyActiveToOld();
	CheckChangeDirection();

	if (rotateDelta != 0)
		Rotate();

	for (i in 0 ..< 4)
		activeFigure[i].x = activeFigure[i].x + dx;
	activeFigureHorizontal = activeFigureHorizontal + dx;

	if (CollisionStatus() < 0)
		CopyOldToActive();

	if (framesWaited < waitCount) { return; }
	framesWaited = 0;

	for (i in 0 ..< 4)
		activeFigure[i].y = activeFigure[i].y + 1;
	activeFigureVertical = activeFigureVertical + 1;

	if (CollisionStatus() < 0)
	{
		for (i in 0 ..< 4) { board[oldFigure[i].x, oldFigure[i].y] = activeFigureColor; }

		waitCount = 30;
		downPressedForThisPiece = false;
		playDrop();
		GenerateNewPiece();

		if (CollisionStatus() < 0) {
			gameStatus = "game over";
			return;
		}
	}
	CheckLines();
}


function IntroScreenInformation() {
	writeCentered(200, "Try to fully fill " + linesToComplete);
	writeCentered(240, "horizontal lines.");
	writeCentered(320, "Press [space] to start.");
}

function GameOverInformation() {
	writeCentered(200, "*** Game over ***");
	writeCentered(240, "You needed " + linesToComplete + " lines.");
	writeCentered(280, "You have done " + linesDoneCounter + " lines.");
	writeCentered(360, "Press [space] to restart");
}

function GameFinishedInformation() {
	writeCentered(200, "***  Game Completed! ***");
	writeCentered(240, "You solved " + linesToComplete + " lines");
	writeCentered(280, "in " + secondsGameTime + " seconds!");
	writeCentered(360, "Press [space] to restart.");
}

function GameRunningInformation() {
	secondsGameTime = (frameCount - gameTimeFrameStart) / 60;
	writeText(10, 200, "Time elapsed: " + secondsGameTime);
	writeText(10, 240, "Remaining lines: " + (linesToComplete - linesDoneCounter));
}


function RestartGame() {
	gameStatus = "game running";
	waitCount = 30;
	ClearBoard();
	GenerateNewPiece();
	linesDoneCounter = 0;
	gameTimeFrameStart = frameCount;
}
RestartGame();
gameStatus = "intro screen";

raylib_Music music = raylib.LoadMusicStream(GC_CurrentExeDir + "/sound/mod/tip - princess of dawn.mod");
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

	if (raylib.IsKeyPressed(KEY_LEFT))  { keyHitThisFrame = true; PushKeystroke(KEYSTROKE_LEFT); }
	if (raylib.IsKeyPressed(KEY_RIGHT)) { keyHitThisFrame = true; PushKeystroke(KEYSTROKE_RIGHT); }
	if (raylib.IsKeyPressed(KEY_UP))    { PushKeystroke(KEYSTROKE_UP); }
	if (raylib.IsKeyPressed(' ')) {
		if (gameStatus == "game running")
			PushKeystroke(KEYSTROKE_SPACE);
		else if (gameStatus == "intro screen")
			gameStatus = "game running";
		else
			RestartGame();
	}
	if (raylib.IsKeyPressed(KEY_DOWN))  { waitCount = 3; downPressedForThisPiece = true; }
	if (raylib.IsKeyReleased(KEY_DOWN)) { waitCount = 30; }

	if (raylib.IsKeyDown(KEY_RIGHT) or raylib.IsKeyDown(KEY_LEFT)) {
		waitCount = 30;
	}

	if (framesKeyRepeat >= 7) {
		framesKeyRepeat = 0;
		if (keyHitThisFrame == false) {
			if (raylib.IsKeyDown(KEY_DOWN) and !raylib.IsKeyDown(KEY_LEFT) and !raylib.IsKeyDown(KEY_RIGHT) and downPressedForThisPiece) {
				waitCount = 3;
			}
			if (raylib.IsKeyDown(KEY_LEFT))  { PushKeystroke(KEYSTROKE_LEFT); }
			if (raylib.IsKeyDown(KEY_RIGHT)) { PushKeystroke(KEYSTROKE_RIGHT); }
		}
		keyHitThisFrame = false;
	}

	if (gameStatus == "game running") { MovePiece(); }

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	DrawBoard();

	if (gameStatus == "intro screen") IntroScreenInformation();
	else if (gameStatus == "game over") GameOverInformation();
	else if (gameStatus == "game finished") GameFinishedInformation();
	else if (gameStatus == "game running") GameRunningInformation();

	raylib.EndDrawing();
	frameCount++;
	framesWaited++;
	framesKeyRepeat++;
}
raylib.UnloadSound(soundExplosion);
raylib.UnloadSound(soundDrop);
raylib.UnloadSound(soundTurn);
raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.ShowCursor();
raylib.CloseWindow();
