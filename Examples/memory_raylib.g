
#template raylib


// DEFINES

#define START_LEVEL 1
#define WAITTIME_COMBINATION 45
#define WAITTIME_GAMEOVER 240
#define TILE_WIDTH 150
#define TILE_HEIGHT 150
#define OUTLINE_WIDTH 180
#define OUTLINE_HEIGHT 180
#define SHEET_NRS_WIDTH 6
#define MAX_ITEMS 28


// GENERIC INCLUDES

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib


// GENERIC GLOBAL VARIABLES

int frameCount = 0;


// CREATING A WINDOW

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Memory");
raylib.SetTargetFPS(60);
raylib.InitAudioDevice();


// SPECIFIC GLOBAL VARIABLES

int level;
int turnsRemaining;
int nrTilesX;
int nrTilesY;
int nrTiles;
int turnWaitCounter = 0;		// after a turn, the computer waits WAITTIME_COMBINATION frames.
int gameOverWaitCounter = 0;	// after a game over, the computer waits WAITTIME_GAMEOVER frames.
string gameStatus = "next level";    // "game running", "next level", "game over", "game completed"
raylib_Rectangle srcRect = raylib_Rectangle(0.0f, 0.0f, 1.0f, 1.0f);
raylib_Vector2 position = raylib_Vector2(0.0f, 0.0f);


// LOADING RESOURCES

// Raylib is normally built without jpg support, so the tiles are loaded from a bmp, which is created when you run the sdl3 version of memory.
raylib_Texture2D sheetTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/memory_tiles.bmp");
raylib_Texture2D outlineTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/memory_outline.png");
if (sheetTexture.id == 0 or outlineTexture.id == 0) {
	while (!raylib.WindowShouldClose()) {
		raylib.BeginDrawing();
		raylib.ClearBackground(COLOR_WHITE);
		raylib.DrawText("The image files cannot be found! First run the SDL3 version, which converts the JPG into a BMP which raylib can load.", 20, 20, 30, COLOR_BLACK);
		raylib.EndDrawing();
	}
	raylib.CloseAudioDevice();
	raylib.CloseWindow();
	return;
}

// Draw a square part of a texture at its original size.
function drawPart(raylib_Texture2D sprite, int sheetX, int sheetY, int size, int x, int y) {
	srcRect.x = sheetX;
	srcRect.y = sheetY;
	srcRect.width = size;
	srcRect.height = size;
	position.x = x;
	position.y = y;
	raylib.DrawTextureRec(sprite, srcRect, position, COLOR_WHITE);
}


// SOUND RELATED

raylib_Wave waveSelect = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/select.wav");
raylib_Sound soundSelect = raylib.LoadSoundFromWave(waveSelect);
raylib.UnloadWave(waveSelect);
raylib_Wave waveCoin = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/coin.wav");
raylib_Sound soundCoin = raylib.LoadSoundFromWave(waveCoin);
raylib.UnloadWave(waveCoin);

function PlaySound1() { raylib.PlaySound(soundSelect); }
function PlaySound2() { raylib.PlaySound(soundCoin); }


// SCREEN MESSAGES

function writeText(int x, int y, int fontSize, string text) {
	raylib.DrawText(text, x+3, y+3, fontSize, 0xff808080);
	raylib.DrawText(text, x, y, fontSize, 0xff4f4040);    // Raylib colors are 0xAABBGGRR.
}

function writeCentered(int y, string text) {
	int textWidth = raylib.MeasureText(text, 30);
	writeText((SCREEN_WIDTH - textWidth) / 2, y, 30, text);
}

function NextLevelInformation() {
	if (level > 1)
		writeCentered(90, "Good Job!");

	writeCentered(180, "Level " + level);
	writeCentered(270, "Solve the memory puzzle");
	writeCentered(330, "consisting of " + nrTiles + " cards");
	writeCentered(390, "within " + turnsRemaining + " turns.");
	writeCentered(480, "Press [space] to start.");
}

function ShowTurnsRemaining() {
	writeText(20, 350, 20, "Turns left: " + turnsRemaining);
}

function GameOverInformation() {
	writeCentered(270, "Game over!");
}

function GameCompletedInformation() {
	writeCentered(180, "Good Job!");
	writeCentered(240, "You completed all levels!");
	writeCentered(300, "Thanks for playing.");
}


// LOGIC

class Item {
	int	x;
	int y;
	bool clickState;
	bool leftAllowed;
	bool picVisible;
	bool visible;
	int picIndex;

	function Init() {
		this.leftAllowed = true;
	}
	function IsWithin(int mouseX, int mouseY) : bool {
		return (mouseX >= this.x) and (mouseX <= (this.x + OUTLINE_WIDTH)) and (mouseY >= this.y) and (mouseY <= (this.y + OUTLINE_HEIGHT));
	}
	function IsClicked() : bool {
		return this.clickState;
	}
	function Handle(int mouseX, int mouseY, bool leftPressed) {
		if not (this.visible)
			return;
		this.clickState = false;
		if (this.IsWithin(mouseX, mouseY)) {
			if (leftPressed and this.leftAllowed) {
				this.leftAllowed = false;
			} else if (!leftPressed and !this.leftAllowed) {
				this.clickState = true;
				this.leftAllowed = true;
				this.picVisible = true;
			}
		} else
			this.leftAllowed = true;
	}
	function Render() {
		if not (this.visible)
			return;
		if (this.picVisible)
			drawPart(outlineTexture, 0, OUTLINE_HEIGHT, OUTLINE_WIDTH, this.x, this.y);
		else
			drawPart(outlineTexture, 0, 0, OUTLINE_WIDTH, this.x, this.y);

		int rijNr = this.picIndex / SHEET_NRS_WIDTH;
		int offsetInRij = this.picIndex % SHEET_NRS_WIDTH;
		if (this.picVisible)
			drawPart(sheetTexture, offsetInRij*TILE_WIDTH, rijNr*TILE_HEIGHT, TILE_WIDTH, this.x+10, this.y+12);
	}
}
Item[MAX_ITEMS] items = [];


function AllCardsSolved() : bool {
	for (i in 0..< nrTiles)
		if (items[i].visible)
			return false;
	return true;
}


function TwoPicturesTurned() : bool {
	int nrTurned = 0;
	for (i in 0..< nrTiles) {
		if (items[i].visible and items[i].picVisible)
			nrTurned++;
	}
	return (nrTurned == 2);
}


function IsSamePicturesTurned() : bool {
	int nrTurned = 0;
	int firstItemIndex = 0;
	for (i in 0..< nrTiles) {
		if (items[i].visible and items[i].picVisible) {
			nrTurned++;
			if (nrTurned == 1)
				firstItemIndex = i;
			if (nrTurned == 2)
				return (items[i].picIndex == items[firstItemIndex].picIndex);
		}
	}
	return false;
}


function HandleSamePictureTurned() : bool {
	int nrTurned = 0;
	int firstItemIndex = 0;
	for (i in 0..< nrTiles) {
		if (items[i].visible and items[i].picVisible) {
			nrTurned++;
			if (nrTurned == 1)
				firstItemIndex = i;
			if (nrTurned == 2) {
				if (items[i].picIndex == items[firstItemIndex].picIndex) {
					items[i].visible = false;
					items[firstItemIndex].visible = false;
					PlaySound2();
					return true;
				} else {
					items[i].picVisible = false;
					items[firstItemIndex].picVisible = false;
					return false;
				}
			}
		}
	}
	return false;
}


function HasPicIndex(int searchIndex) : bool {
	for (i in 0..< nrTiles) {
		if (items[i].picIndex == searchIndex)
			return true;
	}
	return false;
}


function Game(int tilesX, int tilesY, int turns) {
	nrTilesX = tilesX;
	nrTilesY = tilesY;
	nrTiles = tilesX * tilesY;
	turnsRemaining = turns;

	for (i in 0..< nrTiles) {
		items[i].Init();
		items[i].picVisible = false;
		items[i].picIndex = -1;
		items[i].visible = true;
	}

	int nrPics = nrTiles / 2;
	int nrTilesAllocated = 0;
	for (i in 1..nrPics) {
		int chosenPic = raylib.GetRandomValue(0, 50);
		while (HasPicIndex(chosenPic)) {
			chosenPic = raylib.GetRandomValue(0, 50);
		}
		int nrFreePlaces = nrTiles - nrTilesAllocated;
		int picToSet = raylib.GetRandomValue(0, nrFreePlaces-1);
		int picNr = 0;
		for (j in 0..< nrTiles) {
			if (items[j].picIndex == -1) {
				if (picToSet == picNr) {
					items[j].picIndex = chosenPic;
					nrTilesAllocated++;
					break;
				}
				picNr++;
			}				
		}
		nrFreePlaces = nrTiles - nrTilesAllocated;
		picToSet = raylib.GetRandomValue(0, nrFreePlaces-1);
		picNr = 0;
		for (j in 0..< nrTiles) {
			if (items[j].picIndex == -1) {
				if (picToSet == picNr) {
					items[j].picIndex = chosenPic;
					nrTilesAllocated++;
					break;
				}
				picNr++;
			}				
		}
	}

	int totalWidth = nrTilesX * OUTLINE_WIDTH;
	int totalHeight = nrTilesY * OUTLINE_HEIGHT;
	int leftOffset = (SCREEN_WIDTH - totalWidth) / 2;
	int topOffset = (SCREEN_HEIGHT - totalHeight) / 2;

	int counter = 0;
	for (y in 0..< nrTilesY) {
		for (x in 0..< nrTilesX) {
			items[counter].x = leftOffset + (x * OUTLINE_WIDTH);
			items[counter].y = topOffset + (y * OUTLINE_HEIGHT);
			counter++;
		}
	}
}


function SetLevel(int theLevel) : bool {
	level = theLevel;
	if (level == 1)
		Game(2,2,2);	// 4 pictures = 2 turns all revealed.
	else if (level == 2)
		Game(2,3,4);	// 6 pictures = 3 turns all revealed. Plus 1.
	else if (level == 3)
		Game(4,3,8);	// 12 pictures = 6 turns all revealed. Plus 2.
	else if (level == 4)
		Game(4,4,13);	// 16 pictures = 8 turns all revealed. Plus 6.
	else if (level == 5)
		Game(5,4,20);	// 20 pictures = 10 turns all revealed. Plus 10.
	else if (level == 6)
		Game(6,4,26);	// 24 pictures = 12 turns all revealed. Plus 14.
	else if (level == 7)
		Game(7,4,32);	// 28 pictures = 14 turns all revealed. Plus 18.
	else
		return false;
	return true;
}


// INIT

SetLevel(START_LEVEL);
gameStatus = "next level";


// MAINLOOP

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	if (raylib.IsKeyPressed(' ') and (gameStatus != "game running"))
		gameStatus = "game running";

	raylib_Vector2 mouse = raylib.GetMousePosition();
	int mouseX = mouse.x;
	int mouseY = mouse.y;
	bool leftPressed = raylib.IsMouseButtonDown(MOUSE_BUTTON_LEFT);
	if ((gameStatus == "next level") and raylib.IsMouseButtonReleased(MOUSE_BUTTON_LEFT))
		gameStatus = "game running";

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_WHITE);

	for (i in 0..< nrTiles) {
		if not (items[i].visible)
			continue;
		bool oldPicVisible = items[i].picVisible;
		if (turnWaitCounter == 0 and (gameStatus == "game running")) {
			items[i].Handle(mouseX, mouseY, leftPressed);
			if (items[i].IsClicked()) {
				if (!oldPicVisible and items[i].picVisible)
					PlaySound1();
				if (TwoPicturesTurned() and (turnWaitCounter == 0)) {
					turnWaitCounter = WAITTIME_COMBINATION;
					if not (IsSamePicturesTurned())
						turnsRemaining = turnsRemaining - 1;
						if (turnsRemaining == 0) {
							gameStatus = "game over";
							gameOverWaitCounter = WAITTIME_GAMEOVER;
						}
				}
			}
		}
		items[i].Render();
	}

	if (gameStatus == "next level")
		NextLevelInformation();

	if (gameStatus == "game running")
		ShowTurnsRemaining();

	if (gameStatus == "game over")
		GameOverInformation();

	if (gameStatus == "game completed")
		GameCompletedInformation();

	raylib.EndDrawing();
	frameCount++;
	if (turnWaitCounter > 0) {
		turnWaitCounter = turnWaitCounter - 1;
		if (turnWaitCounter == 0) {
			if (HandleSamePictureTurned()) {
				if (AllCardsSolved()) {
					level++;
					gameStatus = "next level";
					if not (SetLevel(level))
						gameStatus = "game completed";
				}
			}
		}
	}
	if (gameOverWaitCounter > 0) {
		gameOverWaitCounter = gameOverWaitCounter - 1;
		if (gameOverWaitCounter == 0) {
			SetLevel(1);
			gameStatus = "next level";
		}
	}
}

raylib.UnloadSound(soundSelect);
raylib.UnloadSound(soundCoin);
raylib.CloseAudioDevice();
raylib.UnloadTexture(outlineTexture);
raylib.UnloadTexture(sheetTexture);
raylib.CloseWindow();
