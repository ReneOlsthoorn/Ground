
// John Conway's Game Of Life.
// Calculate whether the center cell of every 3x3 block on the board is alive with the following rules:
// 1) When a center cell is surrounded by exactly 3 live cells, the center cell is born.
// 2) When the living center cell is surrounded with 2 or 3 colored cells, it remains alive.

#template raylib

#define GRID_ELEMENTS_X 160
#define GRID_ELEMENTS_Y 90
#define GRID_ELEMENT_PIXELS 8
#define GRID_ELEMENT_PIXELS_KERN 7
#define GRID_POSY_OFFSET 0

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

bool optimizedExecution = true;

u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = [ ] asm;
byte[GRID_ELEMENTS_X, GRID_ELEMENTS_Y] board = [ ] asm;
byte[GRID_ELEMENTS_X, GRID_ELEMENTS_Y] nextBoard = [ ] asm;
byte[GRID_ELEMENTS_X, GRID_ELEMENTS_Y] oldBoard = [ ] asm;
// Raylib colors are 0xAABBGGRR.
u32[6] fgColorList = [ 0xff7C7D7D, 0xff00ffff, 0xffffffff, 0xffff00ff, 0xffffff00, 0xffffffff ];
u32[6] bgColorList = [ 0xffBBBBBB, 0xff2DE9FE, 0xffbbbbbb, 0xffff00ff, 0xffffff00, 0xffffffff ];
int frameCount = 0;
int frameCountToStartGeneration = 0;   // The value the frameCount must have to start the Game Of Life generation
int figureShow = 0;
int generations = 0;

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Game Of Life");
raylib.SetTargetFPS(60);
raylib.InitAudioDevice();

// The board is drawn in the pixels array, which is copied to this texture every frame.
g.[pixels_p] = pixels;
raylib_Image boardImage;
boardImage.data = pixels;
boardImage.width = SCREEN_WIDTH;
boardImage.height = SCREEN_HEIGHT;
boardImage.mipmaps = 1;
boardImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D boardTexture = raylib.LoadTextureFromImage(boardImage);

#include game_of_life_helper_raylib.g

function NrNeighbours(int x, int y) : int {
	int nr = 0;
	int theLeft = x-1;
	if (theLeft == -1)
		theLeft = GRID_ELEMENTS_X - 1;
	int theRight = x+1;
	if (theRight == GRID_ELEMENTS_X)
		theRight = 0;
	int theTop = y-1;
	if (theTop == -1)
		theTop = GRID_ELEMENTS_Y - 1;
	int theBottom = y+1;
	if (theBottom == GRID_ELEMENTS_Y)
		theBottom = 0;

	nr = nr + board[theLeft,theTop] + board[x,theTop] + board[theRight,theTop];
	nr = nr + board[theLeft,y] + board[theRight,y];
	nr = nr + board[theLeft,theBottom] + board[x,theBottom] + board[theRight,theBottom];
	return nr;
}

function CalculateCenterCellIn3x3Block(int x, int y) {
	int nrNeighboursAliveIn3x3Block = NrNeighbours(x, y);
	bool isAlive = (board[x,y] == 1);

	// 1) When a center cell is surrounded by exactly 3 live cells, the center cell is born.
	if (nrNeighboursAliveIn3x3Block == 3)
		nextBoard[x,y] = 1; // born or remains alive

	// 2) When the living center cell is surrounded with 2 or 3 colored cells, it remains alive.
	if (nrNeighboursAliveIn3x3Block == 2 && isAlive)
		nextBoard[x,y] = 1;
}


function DoGenerationX64() {

	asm {
	  mov	rcx, GC_GRID_ELEMENTS_X * GC_GRID_ELEMENTS_Y
	  lea	rdx, [nextBoard@main]
	  xor	eax, eax
	  call	StoreBytes
	}

	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X)
			CalculateCenterCellIn3x3Block(x,y);

	bool isOldBoardNextBoard = true;

	asm {
	  xor	ecx, ecx
	  lea	r8, [oldBoard@main]
	  lea	r9, [nextBoard@main]
.loop:
	  mov	al, [r8]
	  cmp	al, [r9]
	  je	.nextElement
	  mov	qword [isOldBoardNextBoard@DoGenerationX64], 0
	  jmp	.exit
.nextElement:
	  inc	r8
	  inc	r9
	  inc	rcx
	  cmp	rcx, GC_GRID_ELEMENTS_X * GC_GRID_ELEMENTS_Y
	  jne	.loop
.exit:
	}

	if not (isOldBoardNextBoard)
		generations++;

	asm {
	  xor	ecx, ecx
	  lea	r8, [oldBoard@main]
	  lea	r9, [board@main]
	  lea	r10, [nextBoard@main]
.loop:
	  mov	al, [r9]
	  mov	[r8], al
	  mov	al, [r10]
	  mov	[r9], al
	  inc	r8
	  inc	r9
	  inc	r10
	  inc	rcx
	  cmp	rcx, GC_GRID_ELEMENTS_X * GC_GRID_ELEMENTS_Y
	  jne	.loop
.exit:
	}
}


function DoGeneration() {
	if (frameCount < frameCountToStartGeneration)
		return;

	if (frameCount % 5 != 0)
		return;

	if (optimizedExecution) {
		DoGenerationX64();
		return;
	}

	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X)
			nextBoard[x,y] = 0;

	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X)
			CalculateCenterCellIn3x3Block(x,y);

	bool isOldBoardNextBoard = true;
	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X)
			if (oldBoard[x,y] != nextBoard[x,y])
				isOldBoardNextBoard = false;

	if not (isOldBoardNextBoard)
		generations++;

	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X) {
			oldBoard[x,y] = board[x,y];
			board[x,y] = nextBoard[x,y];
		}
}

#include game_of_life_patterns.g

function ShowNextFigure() {
	int halfX = GRID_ELEMENTS_X / 2;
	int halfY = GRID_ELEMENTS_Y / 2;

	for (y in 0 ..< GRID_ELEMENTS_Y)
		for (x in 0 ..< GRID_ELEMENTS_X)
			board[x,y] = 0;

	figureShow++;
	if (figureShow == 9)
		figureShow = 1;

	if (figureShow == 1) {
		PlaceSuhajda104P177(55,18);
	}
	if (figureShow == 2) {
		PlaceShip1(135,3);
		Place119P4H1V0(5,10);
		PlaceShip5(130,55);
		PlaceShip2(20,55);
	}
	if (figureShow == 3) {
	    PlaceAchimsp16(15, 16);
		PlaceAchimsp144(20, 40);
		PlaceBeluchenkosp37(70,13);
	}
	if (figureShow == 4) {
		PlacePufferTrain(5, 16);
		PlaceShip3(90,50);
		PlaceShip4(10,50);
		PlaceShip6(50,50);
	}
	if (figureShow == 5) {
		PlaceGliderGun(4,4);
		PlaceGliderEater(21,57);
	}
	if (figureShow == 6) {
		PlacePentomino(halfX-2,halfY-2);
	}
	if (figureShow == 7) {
		PlaceMerzenich(15, 13);
		Place106P135(52,20);
	}
	if (figureShow == 8) {
		PlaceShip8(90,15);
		PlaceShip9(40,1);
	}

	frameCountToStartGeneration = frameCount + 60;
	generations = 0;
}

function PrintInformation() {
	writeText(10, 4, "Figure: " + figureShow + " Generation: " + generations); // + " X: " + gridPosX + " Y: " + gridPosY);
	writeText(10, 26, "Press [space] for next.");
}

raylib_Music music = raylib.LoadMusicStream(GC_CurrentExeDir + "/sound/mod/mlp jeremias days today.mod");
raylib.PlayMusicStream(music);

ShowNextFigure();
while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	if (raylib.IsKeyPressed(' ') or raylib.IsKeyPressedRepeat(' '))
		ShowNextFigure();

	DoGeneration();

	// While dragging, the mouse can be outside the window.
	raylib_Vector2 mousePosition = raylib.GetMousePosition();
	int mouseX = mousePosition.x;
	int mouseY = mousePosition.y;
	if (raylib.IsMouseButtonDown(MOUSE_BUTTON_LEFT)) {
		if (mouseX >= 0 and mouseX < SCREEN_WIDTH and mouseY >= 0 and mouseY < SCREEN_HEIGHT) {
			int gridPosX = mouseX / GRID_ELEMENT_PIXELS;
			int gridPosY = mouseY / GRID_ELEMENT_PIXELS;
			board[gridPosX, gridPosY] = 1;
		}
	}

	DrawBoard();
	raylib.UpdateTexture(boardTexture, pixels);

	raylib.BeginDrawing();
	raylib.DrawTexture(boardTexture, 0, 0, COLOR_WHITE);
	PrintInformation();
	raylib.EndDrawing();

	frameCount++;
}

raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.UnloadTexture(boardTexture);
raylib.CloseWindow();
