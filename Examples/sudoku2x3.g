
//
// Sudoku with a 6x6 grid and boxes of 2 rows x 3 columns.
// Arrow keys move the cursor, 1-6 inserts a number, Space/Backspace/Delete/0 clears it, N = new puzzle, Esc = quit.
//

#template sdl3

#include graphics_defines1280x720.g
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library xmp libxmp.dll xmp

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt


u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
bool StatusRunning = true;
int frameCount = 0;
byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
int screenpitch = SCREEN_LINESIZE;

sdl3.SDL_Init(g.SDL_INIT_VIDEO + g.SDL_INIT_AUDIO);
ptr window = sdl3.SDL_CreateWindow("Sudoku 2x3", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, SCREEN_WIDTH, SCREEN_HEIGHT);
sdl3.SDL_SetTextureScaleMode(texture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_SetRenderVSync(renderer, 1);

#define SCREENFONT256FILEPATH "image/charset_protracker_16x16.png"
#include screen.g

gc.fill(g.[screentext_p], SCREEN_TEXTSIZE, ' ');
gc.fill(g.[screencolor_p], SCREEN_TEXTSIZE, 0x6e);


/*   Puzzle generator   */
// Backtracking generator, same method as https://github.com/vaithak/Sudoku-Generator (MIT), rewritten for 2x3 boxes:
// fill an empty grid at random, then remove numbers as long as the puzzle keeps exactly one solution.
#define GRID_SIZE 6
#define GRID_CELLS 36
#define BOX_COLUMNS 3
#define BOX_ROWS 2
#define NR_CLUES 14		// Less clues is more difficult.

int[GRID_SIZE, GRID_SIZE] puzzle = [];		// What is on the screen. 0 = empty.
int[GRID_SIZE, GRID_SIZE] solution = [];
int[GRID_SIZE, GRID_SIZE] isClue = [];		// 1 = part of the puzzle, so the user cannot change it.
int[GRID_CELLS] removeOrder = [];
int solutionCount = 0;

function IsAllowed(int col, int row, int num) : bool {
	for (i in 0 ..< GRID_SIZE) {
		if (puzzle[i, row] == num)
			return false;
		if (puzzle[col, i] == num)
			return false;
	}
	int startCol = col - (col % BOX_COLUMNS);
	int startRow = row - (row % BOX_ROWS);
	for (y in 0 ..< BOX_ROWS) {
		for (x in 0 ..< BOX_COLUMNS) {
			if (puzzle[startCol + x, startRow + y] == num)
				return false;
		}
	}
	return true;
}

// Fills the empty cells, starting with a random number in each cell.
function FillGrid(int cell) : bool {
	if (cell == GRID_CELLS)
		return true;
	int col = cell % GRID_SIZE;
	int row = cell / GRID_SIZE;
	int firstNum = sdl3.SDL_rand(GRID_SIZE);
	for (i in 0 ..< GRID_SIZE) {
		int num = ((firstNum + i) % GRID_SIZE) + 1;
		if (IsAllowed(col, row, num)) {
			puzzle[col, row] = num;
			if (FillGrid(cell + 1))
				return true;
			puzzle[col, row] = 0;
		}
	}
	return false;
}

// Counts the solutions in solutionCount, but stops at 2 because then the puzzle is not unique.
function CountSolutions(int cell) {
	if (cell == GRID_CELLS) {
		solutionCount = solutionCount + 1;
		return;
	}
	int col = cell % GRID_SIZE;
	int row = cell / GRID_SIZE;
	if (puzzle[col, row] != 0) {
		CountSolutions(cell + 1);
		return;
	}
	for (num in 1 .. GRID_SIZE) {
		if (solutionCount < 2) {
			if (IsAllowed(col, row, num)) {
				puzzle[col, row] = num;
				CountSolutions(cell + 1);
				puzzle[col, row] = 0;
			}
		}
	}
}

function GeneratePuzzle() {
	gc.fill(&puzzle[0,0], sizeof(puzzle), 0);
	FillGrid(0);
	gc.copy(&puzzle[0,0], &solution[0,0], sizeof(puzzle));

	for (i in 0 ..< GRID_CELLS)
		removeOrder[i] = i;
	for (i in 0 ..< GRID_CELLS) {
		int other = i + sdl3.SDL_rand(GRID_CELLS - i);
		int keep = removeOrder[i];
		removeOrder[i] = removeOrder[other];
		removeOrder[other] = keep;
	}

	int nrFilled = GRID_CELLS;
	for (i in 0 ..< GRID_CELLS) {
		if (nrFilled > NR_CLUES) {
			int col = removeOrder[i] % GRID_SIZE;
			int row = removeOrder[i] / GRID_SIZE;
			int removed = puzzle[col, row];
			puzzle[col, row] = 0;
			solutionCount = 0;
			CountSolutions(0);
			if (solutionCount == 1)
				nrFilled = nrFilled - 1;
			else
				puzzle[col, row] = removed;
		}
	}

	for (y in 0 ..< GRID_SIZE) {
		for (x in 0 ..< GRID_SIZE) {
			isClue[x, y] = 0;
			if (puzzle[x, y] != 0)
				isClue[x, y] = 1;
		}
	}
}
/*   End of puzzle generator   */


/*   Drawing   */
// Every box has its own frame: 7 characters wide and 5 high. The board is 2 boxes wide and 3 boxes high.
#define BOX_WIDTH 7
#define BOX_HEIGHT 5
#define BOARD_X 33		// (80 - 2*7) / 2
#define BOARD_Y 15		// (45 - 3*5) / 2
// Colors: the high 4 bits are the background, the low 4 bits the foreground. See ScreenColorPalette.
#define COLOR_TEXT 0x6e
#define COLOR_FRAME 0xee
#define COLOR_CLUE 0x61
#define COLOR_INPUT 0x67
#define CURSOR_BLINK_MS 333		// The C-64 cursor toggles every 20 screen refreshes.

byte[SCREEN_TEXTCOLUMNS, SCREEN_TEXTROWS] screenColors = g.[screencolor_p];
int cursorCol = 0;
int cursorRow = 0;
int cursorStartTime = 0;

function PrintAt(int x, int y, int color, string text) {
	int pos = (y * SCREEN_TEXTCOLUMNS) + x;
	gc.fill(g.[screencolor_p] + pos, gc.strlen(text), color);
	g.[screen_cursor] = pos;
	print(text);
}

function PrintCentered(int y, int color, string text) {
	PrintAt((SCREEN_TEXTCOLUMNS - gc.strlen(text)) / 2, y, color, text);
}

function CellScreenX(int col) : int {
	return BOARD_X + ((col / BOX_COLUMNS) * BOX_WIDTH) + 1 + ((col % BOX_COLUMNS) * 2);
}

function CellScreenY(int row) : int {
	return BOARD_Y + ((row / BOX_ROWS) * BOX_HEIGHT) + 1 + ((row % BOX_ROWS) * 2);
}

function ChangeChar(ptr strPtr, int orgValue, int newValue) asm {
  push	rdi
  push	rdx
  push	rcx
  mov	rdi, [strPtr@ChangeChar]
  mov	rcx, [orgValue@ChangeChar]
  mov	rdx, [newValue@ChangeChar]
.loop:
  mov   al, [rdi]
  test  al, al      ; End of string?
  jz    .done
  cmp   al, cl
  jne   .next
  mov   [rdi], dl   ; Replace character
.next:
  inc	rdi
  jmp	.loop
.done:
  pop	rcx
  pop	rdx
  pop	rdi
}

function DrawBoard() {
	byte[] topLine =    [ 174, 158, 159, 158, 159, 158, 175, 0 ];
	byte[] middleLine = [ 156, 155, 139, 155, 139, 155, 157, 0 ];
	byte[] numberLine = [ 153, ' ', '|', ' ', '|', ' ', 154, 0 ];
	byte[] bottomLine = [ 171, 173, 170, 173, 170, 173, 172, 0 ];

	for (boxY in 0 ..< 3) {
		for (boxX in 0 ..< 2) {
			int left = BOARD_X + (boxX * BOX_WIDTH);
			int top = BOARD_Y + (boxY * BOX_HEIGHT);
			gc.rectfill(g.[screencolor_p] + (top * SCREEN_TEXTCOLUMNS) + left, BOX_WIDTH, BOX_HEIGHT, SCREEN_TEXTCOLUMNS, COLOR_FRAME);
			PrintAt(left, top, COLOR_TEXT, topLine);
			PrintAt(left, top + 1, COLOR_TEXT, numberLine);
			PrintAt(left, top + 2, COLOR_TEXT, middleLine);
			PrintAt(left, top + 3, COLOR_TEXT, numberLine);
			PrintAt(left, top + 4, COLOR_TEXT, bottomLine);
		}
	}

	for (row in 0 ..< GRID_SIZE) {
		for (col in 0 ..< GRID_SIZE) {
			int num = puzzle[col, row];
			if (num != 0) {
				string numText = num;
				int numColor = COLOR_INPUT;
				if (isClue[col, row] == 1)
					numColor = COLOR_CLUE;
				PrintAt(CellScreenX(col), CellScreenY(row), numColor, numText);
			}
		}
	}
}

// Like the C-64: the cursor is the character in reverse video. An empty cell becomes a solid block.
function DrawCursor() {
	int elapsed = sdl3.SDL_GetTicks() - cursorStartTime;
	if ((elapsed / CURSOR_BLINK_MS) % 2 == 0) {
		int x = CellScreenX(cursorCol);
		int y = CellScreenY(cursorRow);
		int color = screenColors[x, y];
		screenColors[x, y] = ((color & 0x0f) << 4) + (color >> 4);
	}
}

function DrawStatus() {
	int nrFilled = 0;
	int nrCorrect = 0;
	for (row in 0 ..< GRID_SIZE) {
		for (col in 0 ..< GRID_SIZE) {
			if (puzzle[col, row] != 0)
				nrFilled = nrFilled + 1;
			if (puzzle[col, row] == solution[col, row])
				nrCorrect = nrCorrect + 1;
		}
	}
	if (nrCorrect == GRID_CELLS)
		PrintCentered(32, COLOR_INPUT, "SOLVED! PRESS N FOR A NEW PUZZLE");
	else if (nrFilled == GRID_CELLS)
		PrintCentered(32, COLOR_INPUT, "NOT CORRECT YET");
}


/*   Input   */
function NewPuzzle() {
	GeneratePuzzle();
	// Put the cursor on the first empty cell.
	int cell = 0;
	while (puzzle[cell % GRID_SIZE, cell / GRID_SIZE] != 0)
		cell = cell + 1;
	cursorCol = cell % GRID_SIZE;
	cursorRow = cell / GRID_SIZE;
}

function SetCell(int num) {
	if (isClue[cursorCol, cursorRow] == 0)
		puzzle[cursorCol, cursorRow] = num;
}

function HandleKey(int key) {
	cursorStartTime = sdl3.SDL_GetTicks();		// The cursor is always visible directly after a key.

	if (key == g.SDL_SCANCODE_LEFT)
		cursorCol = (cursorCol + GRID_SIZE - 1) % GRID_SIZE;
	if (key == g.SDL_SCANCODE_RIGHT)
		cursorCol = (cursorCol + 1) % GRID_SIZE;
	if (key == g.SDL_SCANCODE_UP)
		cursorRow = (cursorRow + GRID_SIZE - 1) % GRID_SIZE;
	if (key == g.SDL_SCANCODE_DOWN)
		cursorRow = (cursorRow + 1) % GRID_SIZE;

	if (key >= g.SDL_SCANCODE_1 and key <= g.SDL_SCANCODE_6)
		SetCell(key - g.SDL_SCANCODE_1 + 1);
	if (key >= g.SDL_SCANCODE_KP_1 and key <= g.SDL_SCANCODE_KP_6)
		SetCell(key - g.SDL_SCANCODE_KP_1 + 1);
	if (key == g.SDL_SCANCODE_0 or key == g.SDL_SCANCODE_KP_0 or key == g.SDL_SCANCODE_SPACE or key == g.SDL_SCANCODE_BACKSPACE or key == g.SDL_SCANCODE_DELETE)
		SetCell(0);

	if (key == g.SDL_SCANCODE_N)
		NewPuzzle();
}


NewPuzzle();
cursorStartTime = sdl3.SDL_GetTicks();

while (StatusRunning)
{
	while (sdl3.SDL_PollEvent(&event[SDL3_EVENT_TYPE_OFFSET])) {
		if (*eventType == g.SDL_EVENT_QUIT)
			StatusRunning = false;

		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE)
				StatusRunning = false;
			HandleKey(*eventScancode);
		}
	}

	sdl3.SDL_LockTexture(texture, null, &pixels, &screenpitch);
	g.[pixels_p] = pixels;
	g.[pixels_screen_p] = pixels;

	gc.fill(g.[screentext_p], SCREEN_TEXTSIZE, ' ');
	gc.fill(g.[screentext_old_p], SCREEN_TEXTSIZE, 0);		// Redraw every character, because a color change alone is not noticed.
	gc.fill(g.[screencolor_p], SCREEN_TEXTSIZE, COLOR_TEXT);

	PrintCentered(11, COLOR_TEXT, "**** SUDOKU 2X3 ****");
	DrawBoard();
	DrawCursor();
	DrawStatus();
	PrintCentered(35, COLOR_TEXT, "ARROWS = MOVE   1-6 = INSERT   SPACE = CLEAR");
	PrintCentered(37, COLOR_TEXT, "N = NEW PUZZLE   ESC = QUIT");

	ScreenDrawTextLines();
	sdl3.SDL_UnlockTexture(texture);
	sdl3.SDL_RenderTexture(renderer, texture, null, null);

	sdl3.SDL_RenderPresent(renderer);
	frameCount++;
}

sdl3.SDL_DestroyTexture(texture);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
FreeScreenBuffers();
