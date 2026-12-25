
#template raylib


// DEFINES

#define BORDERSIZE_HORIZONTAL 50
#define BORDERSIZE_VERTICAL 50
#define NR_PLAYERS 2
#define NR_TREES 10
#define FULL_BULLET_SPEED 4.0
#define COWBOY_WIDTH 8
#define COWBOY_HEIGHT 16
#define COWBOY_FRAMES COWBOY_HEIGHT*16
#define WIN_SCORE 5
#define SCALE_X 5
#define SCALE_Y 4


// GENERIC INCLUDES

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

dll raylib function LoadFileData(string fileName, ptr dataSize) : ptr;
dll raylib function UnloadFileData(ptr data);
dll raylib function LoadMusicStreamFromMemory(string fileType, ptr data, int dataSize) : raylib_Music;


// GENERIC GLOBAL VARIABLES

int frameCount = 0;
string gameStatus = "game running";    // "intro screen", "game running", "game over"


// CREATING A WINDOW

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "High Noon");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();


#include high_noon_animation_raylib.g
#include high_noon_player_raylib.g


// SPECIFIC GLOBAL VARIABLES

Actor[NR_PLAYERS] player = [ ];
Tree[NR_TREES] trees = [ ];
int deathTimeout = 0;			// if there is a death of any player, we need a timeout so the user can enjoy the win moment. Then reset the play. 
ComputerPlayer ai;

function HasTreeHit(int playerX, int playerY) : bool {
	for (i in 0 ..< NR_TREES) {
		if (trees[i].IsHittingPlayer(playerX, playerY))
			return true;
	}
	return false;
}

function ComputerPlayerHasTreeInBulletPath() : bool {
	int p1x = player[0].x;
	int p1y = player[0].y;
	int p2x = player[1].x;
	int p2y = player[1].y;

	for (i in 0 ..< NR_TREES) {
		int tx = trees[i].x;
		int ty = trees[i].y;
		if ((player[1].facingRight and tx >= p2x and tx <= p1x) or (!(player[1].facingRight) and tx <= p2x and tx >= p1x)) {
			if (trees[i].HitHeightWithBullet(tx, player[1].y) > 0)
				return true;
		}
	}
	return false;
}

function NewDuel() {
	// Raise the scores.
	if (player[0].died)
		player[1].score = player[1].score + 1;
	if (player[1].died)
		player[0].score = player[0].score + 1;

	bool scoredEnough = (player[0].score >= WIN_SCORE or player[1].score >= WIN_SCORE);
	bool scoreDifferenceEnough = (gc.abs(player[0].score - player[1].score) >= 1);
	bool humanPlayerWon = scoredEnough and scoreDifferenceEnough and (player[0].score > player[1].score) and !player[0].died;
	bool computerWon = scoredEnough and scoreDifferenceEnough and (player[1].score > player[0].score) and !player[1].died;

	if (humanPlayerWon or computerWon) {
		gameStatus = "game over";
		player[0].died = false;
		player[1].died = false;
		return;
	}
	player[0].died = false;
	player[1].died = false;


	ai.Init();
	ai.timeOut = 60;
	deathTimeout = 0;
	player[0].Init();
	player[0].x = 19.0;
	player[0].y = 22.0;
	player[0].facingRight = true;
	player[1].Init();
	player[1].x = 226.0;
	player[1].y = 140.0;
	player[1].facingRight = false;
	for (i in 0 ..< NR_TREES)
		trees[i].Randomize();
}

function RestartGame() {
	player[0].died = false;
	player[1].died = false;
	gameStatus = "game running";
	ai.Init();
	player[0].score = 0;
	player[1].score = 0;
	NewDuel();
}

RestartGame();
gameStatus = "intro screen";

function writeText(int x, int y, string text) {
	raylib.DrawText(text, x+2, y+2, 30, COLOR_BLACK);
	raylib.DrawText(text, x, y, 30, 0xff00ffff);
}

function writeCentered(int y, string text) {
	int textWidth = raylib.MeasureText(text, 30);
	writeText((SCREEN_WIDTH - textWidth) / 2, y, text);
}

function PrintScore() {
	int score1 = player[0].score;
	if (player[1].died)
		score1 = score1 + 1;
	writeText(50, 10, "Blue: " + score1);
	int score2 = player[1].score;
	if (player[0].died)
		score2 = score2 + 1;
	writeText(640, 10, "White: " + score2);
}

function PrintGameOver() {
	if (player[0].score > player[1].score)
		writeCentered(300, "You Won the High Noon shootout!");
	else
		writeCentered(300, "You lost the High Noon shootout.");
	writeCentered(380, "Press space to restart.");
}

function PrintIntroScreen() {
	writeCentered(220, "Your 1980 Videopac G7000 was ridiculed by your enemy.");
	writeCentered(260, "You meet him at High Noon to settle the case.");
	writeCentered(300, "First player to reach a score of " + WIN_SCORE + " wins.");
	writeCentered(340, "On a draw or death, the match continues.");
	writeCentered(420, "Press [space] to start.");
}

// Raylib only sees the end of a .mod song when the last pattern plays until row 63. This song never ends: its last
// row jumps back to position 1, so LoadMusicStream() would search for the end forever.
// We remove that jump and write the repeating part (position 1 to 45) twice in the pattern table. The music stays
// the same for 7 minutes. After that the song starts again, including the 8 rows of the intro.
i32 modSize = 0;
byte* modData = raylib.LoadFileData(GC_CurrentExeDir + "/sound/mod/tip - joyride.mod", &modSize);
if (modData != null) {
	for (i in 46..< 91)
		modData[952 + i] = modData[952 + i - 45];    // 952 = start of the pattern table
	modData[950] = 91;                               // 950 = number of positions in the song
	int lastNote = 1084 + (36*1024) + (63*16) + 12;  // pattern 36, row 63, channel 3
	modData[lastNote + 2] = modData[lastNote + 2] & 0xf0;    // the lower 4 bits are the effect
	modData[lastNote + 3] = 0;
}
raylib_Music music = raylib.LoadMusicStreamFromMemory(".mod", modData, modSize);
raylib.UnloadFileData(modData);
raylib.PlayMusicStream(music);

// MAINLOOP

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	if (raylib.IsKeyPressed(' ') or raylib.IsKeyPressedRepeat(' ')) {
		if (gameStatus == "game running")
			player[0].Shoot();
		else if (gameStatus == "intro screen")
			gameStatus = "game running";
		else
			RestartGame();
	}

	raylib.BeginDrawing();
	DrawBackground();


	// HUMAN MOVEMENT

	bool playerMoved = false;
	float oldP1x = player[0].x;
	float oldP1y = player[0].y;
	if (raylib.IsKeyDown(KEY_RIGHT)) { player[0].MoveRight(); playerMoved = true; }
	if (raylib.IsKeyDown(KEY_LEFT))  { player[0].MoveLeft();  playerMoved = true; }
	if (raylib.IsKeyDown(KEY_UP))    { player[0].MoveUp();    playerMoved = true; }
	if (raylib.IsKeyDown(KEY_DOWN))  { player[0].MoveDown();  playerMoved = true; }
	if not (playerMoved) {
		if (player[0].action == ACTOR_ACTION_MOVING)
			player[0].action = ACTOR_ACTION_NO_MOVEMENT;
	}
	if (HasTreeHit(player[0].x, player[0].y) or gameStatus != "game running") {		// When hitting a tree, the human player will get stuck.
		player[0].x = oldP1x;
		player[0].y = oldP1y;
	}


	// COMPUTER PLAYER MOVEMENT

	int p1x = player[0].x;
	int p1y = player[0].y;
	int p2x = player[1].x;
	int p2y = player[1].y;
	float oldP2x = p2x;
	float oldP2y = p2y;

	if (gameStatus == "game running") {
	if (ai.otherRouteTimer >= 2) {
		// otherRouteTimer is active after the computer is stuck and now has focus on a new position to be able get loose.
		p1x = ai.otherRouteX;
		p1y = ai.otherRouteY;
		ai.otherRouteTimer = ai.otherRouteTimer - 1;
	} else
		ai.otherRouteTimer = 0;

	bool computerPlayerMoved = false;
	if (ai.timeOut == 0 and deathTimeout == 0) {
	    // de speler schiet een kogel, reageer meteen
	    if (player[0].bullet_flying and ai.otherRouteTimer == 0) {
			ai.stuckCounter = 5;
			ai.BeingStuck();
			if (p1y < p2y)
				ai.otherRouteY = 180;
			else
				ai.otherRouteY = 0;
			ai.otherRouteTimer = 100;
			ai.timeOut = 0;
		}
		if (p1x < p2x and (p2x-p1x) > 10) {
			if (frameCount % 2 == 0) {
				player[1].MoveLeft();
				computerPlayerMoved = true;
			}
		} else if (p1x > p2x and (p1x-p2x) > 10) {
			player[1].MoveRight();
			computerPlayerMoved = true;
		}
		player[1].facingRight = (p1x > p2x);
		if (p1y < p2y and (p2y-p1y) > 8) {
			player[1].MoveUp();
			computerPlayerMoved = true;
		} else if (p1y > p2y and (p1y-p2y) > 5) {
			player[1].MoveDown();
			computerPlayerMoved = true;
		} else {
			bool hasTreeInFront = ComputerPlayerHasTreeInBulletPath();
			if ((player[1].facingRight == (player[0].x > player[1].x)) and !hasTreeInFront and player[0].action != ACTOR_ACTION_DEATH and player[1].action != ACTOR_ACTION_DEATH and ai.otherRouteTimer == 0) {
				player[1].Shoot();
				ai.stuckCounter = 5;
				ai.BeingStuck();
				if (p1y < p2y)
				   ai.otherRouteY = 180;
				else
				   ai.otherRouteY = 0;
				ai.otherRouteTimer = 100;
				ai.timeOut = 30;
			} else if (hasTreeInFront) {
				ai.BeingStuck();
			}
		}
	} else if (deathTimeout == 0)
		ai.timeOut = ai.timeOut - 1;
	
	if not (computerPlayerMoved) {
		//if (player[1].action == ACTOR_ACTION_MOVING)
		//	player[1].SetAction(ACTOR_ACTION_NO_MOVEMENT);
		ai.AddCamping();
	}
	else
		ai.RemoveCamping();

	if (HasTreeHit(player[1].x, player[1].y)) {
		player[1].x = oldP2x;
		if (HasTreeHit(player[1].x, player[1].y)) {
			player[1].y = oldP2y;
			ai.BeingStuck();
		}
	} else
		ai.BeingLoose();

	}

	if (frameCount % 5 == 0) {
		player[0].AnimationTick();
		player[1].AnimationTick();
	}


	// DRAW PLAYERS AND THEIR BULLETS

	player[0].RenderPlayer(COLOR_PLAYER1);
	player[0].MoveBullet();
	if (player[0].bullet_flying)
		player[0].RenderBullet();

	player[1].RenderPlayer(COLOR_PLAYER2);
	player[1].MoveBullet();
	if (player[1].bullet_flying)
		player[1].RenderBullet();


	// DRAW TREES AND CALCULATE BULLET COLLISIONS WITH TREES

	for (i in 0 ..< NR_TREES) {
		trees[i].Draw(i);

		// BULLET COLLISIONS WITH TREES

		if (player[0].bullet_flying and (player[0].bullet_last_hit_tree != i)) {
			int hit = trees[i].HitHeightWithBullet(player[0].bullet_x, player[0].bullet_y);
			player[0].HandleBulletHitOnTree(hit, i);
		}
		if (player[1].bullet_flying and (player[1].bullet_last_hit_tree != i)) {
			hit = trees[i].HitHeightWithBullet(player[1].bullet_x, player[1].bullet_y);
			player[1].HandleBulletHitOnTree(hit, i);
		}
	}


	// BULLET COLLISIONS WITH PLAYERS

	if (player[0].bullet_flying) {
		if (player[0].CheckHit(player[0].bullet_x, player[0].bullet_y)) {
			player[0].bullet_flying = false;
			player[0].SetAction(ACTOR_ACTION_BACKFROMSHOOTING);
		}
		if (player[1].CheckHit(player[0].bullet_x, player[0].bullet_y)) {
			player[0].bullet_flying = false;
			player[0].SetAction(ACTOR_ACTION_BACKFROMSHOOTING);
		}
	}
	if (player[1].bullet_flying) {
		if (player[0].CheckHit(player[1].bullet_x, player[1].bullet_y)) {
			player[1].bullet_flying = false;
			player[1].SetAction(ACTOR_ACTION_BACKFROMSHOOTING);
		}
		if (player[1].CheckHit(player[1].bullet_x, player[1].bullet_y)) {
			player[1].bullet_flying = false;
			player[1].SetAction(ACTOR_ACTION_BACKFROMSHOOTING);
		}
	}


	// DEATH TIMEOUT

	if (deathTimeout > 0 and gameStatus == "game running") {
		deathTimeout = deathTimeout - 1;
		if (deathTimeout == 170)
			playHurt();
		if (deathTimeout == 0)
			NewDuel();
	} else {
		if (player[0].action == ACTOR_ACTION_DEATH or player[1].action == ACTOR_ACTION_DEATH)
			deathTimeout = 200;
	}

	if (gameStatus == "intro screen")
		PrintIntroScreen();
	PrintScore();
	if (gameStatus == "game over")
		PrintGameOver();

	raylib.EndDrawing();
	frameCount++;
}

raylib.UnloadSound(soundShoot);
raylib.UnloadSound(soundHit);
raylib.UnloadSound(soundSelect);
raylib.UnloadSound(soundHurt);
raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.UnloadTexture(framesTexture);
raylib.ShowCursor();
raylib.CloseWindow();
