
// Game called Bertus. Works on Windows and Linux

#template raylib

#define SPRITESHEET_ACTOR_WIDTH 32
#define SPRITESHEET_ACTOR_HEIGHT 32
#define SPRITESHEET_CUBE_WIDTH 64
#define SPRITESHEET_CUBE_HEIGHT 64
#define SPRITESHEET_IMAGE_BALL 3
#define SPRITESHEET_BLOCK_RED 1
#define SPRITESHEET_BLOCK_YELLOW 2
#define SPRITESHEET_BLOCK_BLUE 3
#define GRID_START_X 250
#define GRID_START_Y 100

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

int frameCount = 0;
int level = 1;
int levelCompleteFramecount = 0;
int gameOverFramecount = 0;
int nrBlocksHit = 0;
int nrEnemyBalls = 4;
int score = 1000;
int SeedRandom = 12313;
int[] jumpSimulation = [-6,-4,-2,-1,0,0,0,0,0,0,0,0,1,2,4,6] asm;  // Simulates a jump
int[] randomBallSpread = [0,1,2,3,4,5,6,1,2,3,4,5,2,3,4,3] asm;
int[] blockState =  [0,0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0] asm;  // length: 49. State of each possible block.
// The positions of the grid:
//  0,  1,  2,  3,  4,  5,  6
//    7,  8,  9, 10, 11, 12
// 14, 15, 16, 17, 18, 19, 20 
//   21, 22, 23, 24, 25, 26
// 28, 29, 30, 31, 32, 33, 34
//   35, 36, 37, 38, 39, 40
// 42, 43, 44, 45, 46, 47, 48
int[] level1 = [3,9,10,16,17,18,22,23,24,25,29,30,31,32,33,35,36,37,38,39,40,42,43,44,45,46,47,48] asm;  // which blocks of the blockState are solid. Defines the shape of the level.
int[] level2 = [7,9,10,12,14,15,16,18,19,20,21,22,23,24,25,26,29,30,31,32,33,36,37,38,39,43,44,45,46,47] asm;
int[] level3 = [8,9,10,11,15,16,17,18,19,21,22,25,26,29,30,32,33,35,36,37,38,39,40,42,43,44,45,46,47,48] asm;
int[] level4 = [1,2,4,5,7,8,9,10,11,12,14,15,17,19,20,21,22,23,24,25,26,28,30,31,32,34,35,36,37,38,39,40] asm;
int* levelPtr = &level1[0];
int levelSize = sizeof(level1) / sizeof(int);


raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Bertus");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();

raylib_Texture2D spritesheet = raylib.LoadTexture(GC_CurrentExeDir + "/image/Bertus.png");
if (spritesheet.id == 0) {
	raylib.CloseAudioDevice();
	raylib.CloseWindow();
	return;
}

raylib_Rectangle srcRect = raylib_Rectangle(0.0f, 0.0f, 1.0f, 1.0f);
raylib_Rectangle destRect = raylib_Rectangle(0.0f, 0.0f, 1.0f, 1.0f);
raylib_Vector2 origin = raylib_Vector2(0.0f, 0.0f);

// Draw a part of the spritesheet. The x and y are relative to the start of the grid.
function drawSprite(int sheetX, int sheetY, int width, int height, int x, int y) {
	srcRect.x = sheetX;
	srcRect.y = sheetY;
	srcRect.width = width;
	srcRect.height = height;
	destRect.x = GRID_START_X + x;
	destRect.y = GRID_START_Y + y;
	destRect.width = width;
	destRect.height = height;
	raylib.DrawTexturePro(spritesheet, srcRect, destRect, origin, 0.0f, COLOR_WHITE);
}

function writeText(int x, int y, string text) {
	raylib.DrawText(text, x+2, y+2, 30, COLOR_BLACK);
	raylib.DrawText(text, x, y, 30, 0xff80ff80);
}

// The same random numbers as SDL_rand_bits_r() gives.
function randomBits() : int {
	SeedRandom = (SeedRandom * 0xff1cd035) + 5;
	return (SeedRandom >> 32) & 0x7fffffff;
}


// Loading sounds...
raylib_Wave waveJump = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/jump.wav");
raylib_Sound soundJump = raylib.LoadSoundFromWave(waveJump);
raylib.UnloadWave(waveJump);
raylib_Wave waveFall = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/fall.wav");
raylib_Sound soundFall = raylib.LoadSoundFromWave(waveFall);
raylib.UnloadWave(waveFall);
raylib_Wave waveHurt = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hurt.wav");
raylib_Sound soundHurt = raylib.LoadSoundFromWave(waveHurt);
raylib.UnloadWave(waveHurt);

function playJump() { raylib.PlaySound(soundJump); }
function playFall() { raylib.PlaySound(soundFall); }
function playHurt() { raylib.PlaySound(soundHurt); }

function deleteSoundObjects() {
	raylib.UnloadSound(soundJump);
	raylib.UnloadSound(soundFall);
	raylib.UnloadSound(soundHurt);
}


class CubeShape {
	int x;
	int y;
	function nrElements() { return levelSize; }
	function getIndexForElement(int elementNr) { return levelPtr[elementNr]; }
	function getXY(int elementNr) {
		int theIndex = this.getIndexForElement(elementNr);
		int theRow = theIndex / 7;
		bool isOneven = ((theRow % 2) == 1);
		int remaining = theIndex % 7;
		this.y = theRow * 48;
		this.x = remaining * SPRITESHEET_CUBE_WIDTH;
		if (isOneven) { this.x = this.x + 32; }
	}
}


class Actor {
	int x;
	int y;
	int arrivedAtIndex;
	int movex;
	int movey;
	int image;
	int jumpSimulationPosition;
	bool visible;
	bool falling;
	int fallenOffCounter;
	int waitingTime;

	function draw() {
		if (this.waitingTime > 0) { return; }
		if (this.visible == true) {
			drawSprite(this.image * SPRITESHEET_ACTOR_WIDTH, 0, SPRITESHEET_ACTOR_WIDTH, SPRITESHEET_ACTOR_HEIGHT, this.x, this.y);
		}
	}
	function jump(newX, newY, newImage) {
		this.movex = newX;
		this.movey = newY;
		this.image = newImage;
		this.jumpSimulationPosition = 0;
		this.falling = false;
	}
	function isHit(int otherX, int otherY) : bool {
		return gc.abs(otherX-this.x) < 16 && gc.abs(otherY-this.y) < 16;
	}
	function isArrivedAtBlock() {
		return (this.falling == false and this.movex == 0 and this.movey == 0);
	}
	function move() {
		this.arrivedAtIndex = -1;
		if (this.waitingTime > 0) {
			this.waitingTime--;
			return;
		}
		if (this.movex < 0) {
			this.x = this.x - 2;
			this.movex = this.movex + 2;
		}
		if (this.movex > 0) {
			this.x = this.x + 2;
			this.movex = this.movex - 2;
		}
		if (this.falling) {
			this.y = this.y + 3;
			if (this.y >= (525 - GRID_START_Y)) {
				this.visible = false;
				this.movex = 0;
				this.movey = 0;
				this.falling = false;
			}
		}
		else {
			if (this.movey < 0) {
				this.y = this.y - 3 + jumpSimulation[this.jumpSimulationPosition];
				this.movey = this.movey + 3;
			}
			if (this.movey > 0) {
				this.y = this.y + 3 + jumpSimulation[this.jumpSimulationPosition];
				this.movey = this.movey - 3;
			}
			this.jumpSimulationPosition++;
		}
		if (this.fallenOffCounter > 0) { this.fallenOffCounter++; }
	}
	function reset() {
		this.waitingTime = 0;
		this.jumpSimulationPosition = 0;
		this.movex = 0;
		this.movey = 0;
		this.visible = false;
		this.falling = false;
		this.arrivedAtIndex = -1;
		this.fallenOffCounter = 0;
	}
}

CubeShape shape;
Actor bertus;
Actor[4] balls = [ ];

function initBertus() {
	bertus.reset();
	shape.getXY(0);
	bertus.x = shape.x+16;
	bertus.y = shape.y;
	bertus.image = 7;
	bertus.visible = true;
}

function getRandomLevelIndex() : int {
	int randomValue = randomBallSpread[(randomBits() % 16)];
	return randomValue;
}

function initBall(int idx) {
	balls[idx].reset();
	bool goodValue = false;
	while (goodValue == false) {
		goodValue = true;
		shape.x = getRandomLevelIndex() * 64;
		if ((shape.x+16) == bertus.x and nrBlocksHit < 2) { goodValue = false; }
		for (i in 0 ..< nrEnemyBalls) {
			if (i != idx) {
				if ((shape.x+16) == balls[i].x) { goodValue = false; }
			}
		}
	}
	balls[idx].x = shape.x+16;
	balls[idx].y = 0 - GRID_START_Y;
	balls[idx].image = SPRITESHEET_IMAGE_BALL;
	balls[idx].visible = true;
	balls[idx].falling = true;
	balls[idx].waitingTime = getRandomLevelIndex() * 20;
}


function GotoLevel() {
	// SeedRandom = 123123;
	if (level == 1)
		score = 1000;
	nrBlocksHit = 0;
	bertus.reset();
	for (i in 0 ..< nrEnemyBalls) { balls[i].reset(); }
	levelCompleteFramecount = 0;
	gameOverFramecount = 0;
	for (i in 0..48) { blockState[i] = 0; }
	if (level == 1) { levelPtr = &level1[0]; levelSize = sizeof(level1) / sizeof(int); }
	if (level == 2) { levelPtr = &level2[0]; levelSize = sizeof(level2) / sizeof(int); }
	if (level == 3) { levelPtr = &level3[0]; levelSize = sizeof(level3) / sizeof(int); }
	if (level == 4) { levelPtr = &level4[0]; levelSize = sizeof(level4) / sizeof(int); }
	for (i in 0..< shape.nrElements()) {
		int indexForElement = shape.getIndexForElement(i);
		blockState[indexForElement] = SPRITESHEET_BLOCK_BLUE;
	}
	initBertus();
	for (i in 0 ..< nrEnemyBalls) { initBall(i); }
}


function Draw() {
	if (bertus.fallenOffCounter == 16) { playFall(); }
	if (bertus.fallenOffCounter >= 16) { bertus.draw(); }
	for (i in 0 ..< nrEnemyBalls) {
		if (balls[i].fallenOffCounter >= 16)
			balls[i].draw();
	}

	for (i in 0..< shape.nrElements()) {
		shape.getXY(i);
		int indexForElement = shape.getIndexForElement(i);
		int blockImage = blockState[indexForElement];
		drawSprite(0, blockImage * SPRITESHEET_CUBE_HEIGHT, SPRITESHEET_CUBE_WIDTH, SPRITESHEET_CUBE_HEIGHT, shape.x, shape.y + 14);
	}

	if (bertus.fallenOffCounter < 16) { bertus.draw(); }
	for (i in 0 ..< nrEnemyBalls) {
		if (balls[i].fallenOffCounter < 16) {
			balls[i].draw();
		}
	}
}


function MoveElements() {
	bertus.move();
	for (j in 0 ..< nrEnemyBalls) {
		if (j % 2 == 0) {
			if (frameCount % 3 == 0 or balls[j].falling) { balls[j].move();	}
		} else {
			if (frameCount % 2 == 0 or balls[j].falling) { balls[j].move();	}
		}
	}

	// Is Bertus or a ball arrived at a block?
	for (i in 0..< shape.nrElements()) {
		shape.getXY(i);
		int theIndex = shape.getIndexForElement(i);
		if (bertus.fallenOffCounter == 0 && bertus.x == (shape.x+16) && bertus.y == shape.y) {
			bertus.arrivedAtIndex = theIndex;
			blockState[theIndex] = SPRITESHEET_BLOCK_YELLOW;
		}
		int random = 0;
		for (j in 0 ..< nrEnemyBalls) {
			if (balls[j].fallenOffCounter == 0 && balls[j].x == (shape.x+16) && balls[j].y >= shape.y && balls[j].y <= shape.y+5) {
				balls[j].arrivedAtIndex = theIndex;
				random = randomBits();
				if (random % 2 == 0) {
					balls[j].jump(32,48,SPRITESHEET_IMAGE_BALL);
				} else {
					balls[j].jump(-32,48,SPRITESHEET_IMAGE_BALL);
				}
			}
		}
	}

	if (bertus.fallenOffCounter == 0) {
		for (j in 0 ..< nrEnemyBalls) {
			if (balls[j].fallenOffCounter == 0 && balls[j].falling == false && bertus.isHit(balls[j].x, balls[j].y)) {
				gameOverFramecount = 1;
			}
		}
	}

	if (bertus.isArrivedAtBlock() and bertus.arrivedAtIndex == -1) {
		bertus.falling = true;
		bertus.fallenOffCounter = 1;
	}

	if (bertus.visible == false) { bertus.visible = true; gameOverFramecount = 1; }
	for (j in 0 ..< nrEnemyBalls) {
		if (balls[j].visible == false && balls[j].waitingTime == 0) {
			initBall(j);
		}
	}

	for (j in 0 ..< nrEnemyBalls) {
		if (balls[j].falling == false and balls[j].isArrivedAtBlock() and balls[j].arrivedAtIndex == -1) {
			balls[j].falling = true;
			balls[j].fallenOffCounter = 1;
		}
	}

	// All blocks are stepped on?
	bool allBlocksHit = true;
	nrBlocksHit = 0;
	for (i in 0..48) {
		if (blockState[i] == SPRITESHEET_BLOCK_BLUE) { allBlocksHit = false; }
		if (blockState[i] == SPRITESHEET_BLOCK_YELLOW) { nrBlocksHit++; }
	}
	if (allBlocksHit) {	levelCompleteFramecount = 1; }
}

function PrintTheScore() { writeText(60, 90, "Score: " + score); }

function LevelIsComplete() {
	levelCompleteFramecount++;
	if (level == 4) {
		writeText(180, 180, "All 4 levels completed!");
		writeText(300, 240, "Game finished!");
		writeText(300, 300, "Score is " + score);
		writeText(180, 390, "Press [space] to restart.");
	}
	else {
		writeText(300, 210, "Level " + level + " complete!");
		if (levelCompleteFramecount > 125) {
			level++;
			GotoLevel();
		} else {
			for (i in 0..< shape.nrElements()) {
				shape.getXY(i);
				int theIndex = shape.getIndexForElement(i);
				int theBlockNr = SPRITESHEET_BLOCK_YELLOW;
				int remain = (levelCompleteFramecount / 10) % 2;
				if (remain == 1) { theBlockNr = SPRITESHEET_BLOCK_BLUE; }
				blockState[theIndex] = theBlockNr;
			}
		}
	}
}

function GameIsOver() {
	writeText(300, 210, "*** Game over! ***");
	writeText(300, 270, "    Try again...");
	gameOverFramecount++;
	if (gameOverFramecount == 2)
		playHurt();
	if (gameOverFramecount > 125) {	
		GotoLevel();
	}
}

raylib_Music music = raylib.LoadMusicStream(GC_CurrentExeDir + "/sound/mod/mlp magic-78.mod");
raylib.PlayMusicStream(music);

// BEGIN Mainloop:
GotoLevel();
while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	if (raylib.IsKeyDown(' ') and levelCompleteFramecount > 0 and level == 4) {
		level = 1;
		GotoLevel();
	}

	if ((bertus.movex == 0) && (bertus.movey == 0)) {
		if (bertus.falling == false and bertus.visible == true) {
			if (raylib.IsKeyDown(KEY_LEFT))  { bertus.jump(-32,-48,0); score--;  playJump(); }    // naar boven links
			if (raylib.IsKeyDown(KEY_RIGHT)) { bertus.jump(32,48,5);   score--;  playJump(); }    // naar onder rechts
			if (raylib.IsKeyDown(KEY_UP))    { bertus.jump(32,-48,1);  score--;  playJump(); }    // naar boven rechts
			if (raylib.IsKeyDown(KEY_DOWN))  { bertus.jump(-32,48,7);  score--;  playJump(); }    // naar onder links
		}
	}

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);

	Draw();
	if (levelCompleteFramecount == 0 and gameOverFramecount == 0)
		MoveElements();

	if (levelCompleteFramecount > 0)
		LevelIsComplete();
	else if (gameOverFramecount > 0)
		GameIsOver();
	else if (gameOverFramecount == 0 and levelCompleteFramecount == 0)
		PrintTheScore();

	raylib.EndDrawing();
	frameCount++;
	if (frameCount % 60 == 0 and score > 0 and levelCompleteFramecount == 0) { score--; }
}
// END Mainloop


deleteSoundObjects();
raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.UnloadTexture(spritesheet);
raylib.ShowCursor();
raylib.CloseWindow();
