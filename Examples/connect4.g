
#template sdl3

#include graphics_defines960x560.g
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt

bool StatusRunning = true;
int frameCount = 0;
byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
int pitch = SCREEN_LINESIZE;
f32[4] srcRect = [];
f32[4] destRect = [];
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;

int[7,6] board = [ ] asm;
string boardStr = "123456712345671234567123456712345671234567";

function BoardToString() {
	byte* p = &boardStr;
	for (y in 0 ..< 6)
		for (x in 0 ..< 7)
			p[(y*7)+x] = board[x,y]+48;
}

function StringToBoard() {
	byte* p = &boardStr;
	for (y in 0 ..< 6)
		for (x in 0 ..< 7)
			board[x,y] = p[(y*7)+x]-48;
}

//board[0,5] = 1;  board[1,5] = 2;
BoardToString();  // initially fill the boardStr with valid values.

function IsPointInCircle(float px, float py, float cx, float cy, float radius) : bool {
    float dx = px - cx;
    float dy = py - cy;
    bool result = (dx * dx + dy * dy) < (radius * radius);
	return result;
}


sdl3.SDL_Init(g.SDL_INIT_VIDEO);
ptr window = sdl3.SDL_CreateWindow("Connect Four", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
sdl3.SDL_SetRenderVSync(renderer, 1);

ptr surface = sdl3_image.IMG_Load("image/connect4_board.png");
if (surface == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }
ptr convertedSurface = sdl3.SDL_ConvertSurface(surface, g.SDL_PIXELFORMAT_ARGB8888);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, SCREEN_WIDTH, SCREEN_HEIGHT);

SDL_Surface* psurface = convertedSurface;
ptr surfacePixels = *psurface.pixels;
sdl3.SDL_LockTexture(texture, null, &pixels, &pitch);
sdl3.SDL_memcpy(pixels, surfacePixels, SCREEN_HEIGHT * SCREEN_WIDTH * SCREEN_PIXELSIZE);

//for (m in 0..< 6) { for (n in 0..< 7) { for (y in 0..< SCREEN_HEIGHT) {  for (x in 0..< SCREEN_WIDTH) {
//		if (IsPointInCircle(x, y, (273.0 + (n * 70.5)), (117.0 + (m * 70.5)), 27.0)) pixels[x,y] = 0xffff0000;
//} } } }
sdl3.SDL_UnlockTexture(texture);

// ptr texture = sdl3.SDL_CreateTextureFromSurface(renderer, convertedSurface);
sdl3.SDL_SetTextureScaleMode(texture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_DestroySurface(surface);
sdl3.SDL_DestroySurface(convertedSurface);

surface = sdl3_image.IMG_Load("image/connect4_p1.png");
ptr p1Texture = sdl3.SDL_CreateTextureFromSurface(renderer, surface);
sdl3.SDL_SetTextureScaleMode(p1Texture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_DestroySurface(surface);
surface = sdl3_image.IMG_Load("image/connect4_p2.png");
ptr p2Texture = sdl3.SDL_CreateTextureFromSurface(renderer, surface);
sdl3.SDL_SetTextureScaleMode(p2Texture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_DestroySurface(surface);


function writeText(ptr renderer, float x, float y, string text) {
	sdl3.SDL_SetRenderScale(renderer, 3.0, 4.0);
	sdl3.SDL_SetRenderDrawColor(renderer, 0x00, 0x00, 0x00, 0xff);
	sdl3.SDL_RenderDebugText(renderer, x+0.5, y+0.5, text);
	sdl3.SDL_SetRenderDrawColor(renderer, 0xef, 0xef, 0xef, 0xff);
	sdl3.SDL_RenderDebugText(renderer, x, y, text);
}

function ShowPieceAdd(int pieceX, int pieceY) {
	writeText(renderer, 60.0, 80.0, "X: " + pieceX + " y: " + pieceY);
}


function DrawPieces() {
	for (y in 0 ..< 6) {
		for (x in 0 ..< 7) {
			int piece = board[x,y];

			if (piece != 0) {
				ptr thePlayerTexture = p1Texture;
				if (piece == 2)
					thePlayerTexture = p2Texture;

				srcRect[0] = 0;  srcRect[1] = 0; srcRect[2] = 60; srcRect[3] = 60;
				destRect[0] = 243 + (x * 70.5);  destRect[1] = 87 + (y * 70.5); destRect[2] = 60; destRect[3] = 60;
				sdl3.SDL_SetRenderScale(renderer, 1.0, 1.0);
				sdl3.SDL_RenderTextureRotated(renderer, thePlayerTexture, srcRect, destRect, 0.0, null, g.SDL_FLIP_NONE);
			}
		}
	}
}


function AddPiece(int pieceX, int playerNr) {
	for (y in 0 ..< 6) {
		int checkY = 5 - y;
		if (board[pieceX, checkY] == 0) {
			board[pieceX, checkY] = playerNr;
			return;
		}
	}
}


// ---- Computer opponent: a small minimax search, player 2 is the computer ----
#define SEARCH_DEPTH 7
#define WIN_SCORE 100000

int[7] columnOrder = [3, 2, 4, 1, 5, 0, 6] asm;  // center first, that makes the search faster.

// Returns the row where a new piece will land, or -1 when the column is full.
function GetFreeRow(int column) : int {
	for (y in 0 ..< 6) {
		if (board[column, 5 - y] == 0)
			return 5 - y;
	}
	return -1;
}

// Score of 4 cells in a line. Positive is good for the computer, negative is good for the human.
function ScoreLine(int x, int y, int dx, int dy) : int {
	int human = 0;
	int computer = 0;
	for (i in 0 ..< 4) {
		int piece = board[x + (i*dx), y + (i*dy)];
		if (piece == 1)
			human++;
		if (piece == 2)
			computer++;
	}
	if (human > 0 and computer > 0) return 0;  // nobody can use this line anymore.
	if (computer == 4) return WIN_SCORE;
	if (computer == 3) return 100;
	if (computer == 2) return 10;
	if (human == 4) return 0 - WIN_SCORE;
	if (human == 3) return -100;
	if (human == 2) return -10;
	return 0;
}

// Score of the entire board. Returns exactly WIN_SCORE or -WIN_SCORE when somebody has four in a row.
function ScoreBoard() : int {
	int total = 0;
	for (y in 0 ..< 6) {
		if (board[3,y] == 2) total = total + 3;  // the center column is valuable.
		if (board[3,y] == 1) total = total - 3;
		for (x in 0 ..< 7) {
			for (direction in 0 ..< 4) {
				int dx = 1;  // horizontal
				int dy = 0;
				if (direction == 1) { dx = 0; dy = 1; }   // vertical
				if (direction == 2) { dx = 1; dy = 1; }   // diagonal down
				if (direction == 3) { dx = 1; dy = -1; }  // diagonal up
				int endX = x + (3*dx);
				int endY = y + (3*dy);
				if (endX < 7 and endY >= 0 and endY < 6) {
					int score = ScoreLine(x, y, dx, dy);
					if (score == WIN_SCORE or score == 0 - WIN_SCORE)
						return score;
					total = total + score;
				}
			}
		}
	}
	return total;
}

// The computer wants the highest score, the human wants the lowest score.
// alpha and beta are the best scores found so far for the computer and the human.
function Minimax(int player, int depth, int alpha, int beta) : int {
	int score = ScoreBoard();
	if (score == WIN_SCORE) return score + depth;  // + depth: prefer a quick win...
	if (score == 0 - WIN_SCORE) return score - depth;  // ...and postpone a loss.
	if (depth == 0) return score;

	bool moveFound = false;
	for (i in 0 ..< 7) {
		int column = columnOrder[i];
		int row = GetFreeRow(column);
		if (row >= 0) {
			moveFound = true;
			board[column, row] = player;
			score = Minimax(3 - player, depth - 1, alpha, beta);
			board[column, row] = 0;

			if (player == 2 and score > alpha) alpha = score;
			if (player == 1 and score < beta) beta = score;
			if (alpha >= beta) break;  // the other player will never allow this position.
		}
	}
	if (!moveFound) return 0;  // the board is full: a draw.
	if (player == 2) return alpha;
	return beta;
}


function MakeOpponentMove() {
	int score = ScoreBoard();
	if (score == WIN_SCORE or score == 0 - WIN_SCORE)
		return;  // the game is already over.

	int bestColumn = -1;
	int bestScore = -1000000;
	for (i in 0 ..< 7) {
		int column = columnOrder[i];
		int row = GetFreeRow(column);
		if (row >= 0) {
			board[column, row] = 2;
			score = Minimax(1, SEARCH_DEPTH - 1, bestScore, 1000000);
			board[column, row] = 0;
			if (score > bestScore) {
				bestScore = score;
				bestColumn = column;
			}
		}
	}
	if (bestColumn >= 0)  // -1 means that the board is full.
		AddPiece(bestColumn, 2);
}


function IsBoardFull() : bool {
	for (x in 0 ..< 7) {
		if (board[x,0] == 0)
			return false;
	}
	return true;
}

function IsGameOver() : bool {
	int score = ScoreBoard();
	return (score == WIN_SCORE or score == 0 - WIN_SCORE or IsBoardFull());
}

function ShowResult() {
	int score = ScoreBoard();
	if (score == WIN_SCORE)
		writeText(renderer, 104.0, 4.0, "Computer wins!");
	else if (score == 0 - WIN_SCORE)
		writeText(renderer, 128.0, 4.0, "You win!");
	else if (IsBoardFull())
		writeText(renderer, 112.0, 4.0, "It's a draw!");
}


bool pieceAdded = false;
while (StatusRunning)
{
	sdl3.SDL_SetRenderDrawColor(renderer, 0x00, 0x00, 0x00, 0xff);
	sdl3.SDL_RenderClear(renderer);

	while (sdl3.SDL_PollEvent(&event[SDL3_EVENT_TYPE_OFFSET])) {
		if (*eventType == g.SDL_EVENT_QUIT)
			StatusRunning = false;

		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE)
				StatusRunning = false;
		}
	}

	u8* keyState = sdl3.SDL_GetKeyboardState(null);
	if (keyState[g.SDL_SCANCODE_UP]) { }
	if (keyState[g.SDL_SCANCODE_LEFT]) { }
	if (keyState[g.SDL_SCANCODE_RIGHT]) { }
	if (keyState[g.SDL_SCANCODE_DOWN]) { }

	bool mouseLeftPressed = false;
	bool mouseRightPressed = false;
	f32 mouseX;
	f32 mouseY;
	u32 mouseState = sdl3.SDL_GetMouseState(&mouseX, &mouseY);
	mouseLeftPressed = mouseState & g.SDL_BUTTON_LMASK;

	DrawPieces();
	sdl3.SDL_RenderTexture(renderer, texture, null, null);

	if (mouseLeftPressed and (!pieceAdded)) {
		int newPieceX = (mouseX - 273) / 70.5;
		int newPieceY = (mouseY - 117) / 70.5;
		if (newPieceX >= 0 and newPieceX < 7) {  // ignore a click beside the board.
			if (GetFreeRow(newPieceX) >= 0 and (!IsGameOver())) {
				AddPiece(newPieceX, 1);
				pieceAdded = true;
			}
		}
	}

	ShowResult();

	sdl3.SDL_RenderPresent(renderer);
	frameCount++;

	if (pieceAdded and (!mouseLeftPressed)) {
		pieceAdded = false;
		MakeOpponentMove();
	}

}

sdl3.SDL_DestroyTexture(p1Texture);
sdl3.SDL_DestroyTexture(p2Texture);
sdl3.SDL_DestroyTexture(texture);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
