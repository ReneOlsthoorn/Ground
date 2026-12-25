
// Game called Bugs. Works on Windows and Linux

#template raylib

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #include msvcrt.g
#windows #dllalias cruntime msvcrt

#define NR_BUGS 5

dll raylib function LoadFileData(string fileName, ptr dataSize) : ptr;
dll raylib function UnloadFileData(ptr data);
dll raylib function LoadMusicStreamFromMemory(string fileType, ptr data, int dataSize) : raylib_Music;

int frameCount = 0;
string gameStatus = "intro screen";    // "intro screen", "game running", "next level", "game over"
int nextLevelCount = 0;
int RandomSeed = 123123;

function IsPointInCircle(float px, float py, float cx, float cy, float radius) : bool {
    float dx = px - cx;
    float dy = py - cy;
    bool result = (dx * dx + dy * dy) < (radius * radius);
	return result;
}

// The same random numbers as SDL_randf_r() gives: from 0.0 up to 1.0
function randomFloat() : float {
	RandomSeed = (RandomSeed * 0xff1cd035) + 5;
	int bits = (RandomSeed >> 40) & 0xffffff;
	return bits / 16777216.0;
}

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Bugs");
raylib.SetTargetFPS(60);
raylib.InitAudioDevice();

// Raylib is normally built without jpg support, so the background is loaded from a bmp which is created when running the bug_sdl3.g
raylib_Texture2D woodTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/bugs_wood.bmp");
raylib_Texture2D bugTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/bug.png");
raylib_Texture2D bug2Texture = raylib.LoadTexture(GC_CurrentExeDir + "/image/bug2.png");
if (woodTexture.id == 0 or bugTexture.id == 0 or bug2Texture.id == 0) {
	while (!raylib.WindowShouldClose()) {
		raylib.BeginDrawing();
		raylib.ClearBackground(COLOR_WHITE);
		raylib.DrawText("The image files cannot be found! First run bugs_sdl3 which creates the bmp file.", 20, 20, 30, COLOR_BLACK);
		raylib.EndDrawing();
	}
	raylib.CloseAudioDevice();
	raylib.CloseWindow();
	return;
}

// The bug is drawn from a 59x59 part of the image and is stretched to 59x63.
// Raylib places the origin at the x and y of destRect, and also rotates around it.
raylib_Rectangle srcRect = raylib_Rectangle(0.0f, 0.0f, 59.0f, 59.0f);
raylib_Rectangle destRect = raylib_Rectangle(0.0f, 0.0f, 59.0f, 63.0f);
raylib_Vector2 origin = raylib_Vector2(29.5f, 31.5f);

function drawBug(raylib_Texture2D sprite, float x, float y, float rotation) {
	destRect.x = x - 0.5;
	destRect.y = y + 1.5;
	raylib.DrawTexturePro(sprite, srcRect, destRect, origin, rotation, COLOR_WHITE);
}

// Raylib only sees the end of a .mod song when the last pattern plays until row 63. In this song every pattern
// stops at row 15 with a pattern break, so LoadMusicStream() would search for the end forever.
// The song ends with pattern 2 played twice. We copy its 16 rows to the end of the pattern (rows 48 to 63) and
// let the pattern break jump to row 48. The music stays the same, but now the song has an end.
i32 modSize = 0;
byte* modData = raylib.LoadFileData(GC_CurrentExeDir + "/sound/mod/bbc bottle of acid.mod", &modSize);
if (modData != null) {
	int pattern = 1084 + (2 * 1024);       // 1084 = size of the header, 1024 = size of a pattern
	for (i in 0..< 256)                    // 16 rows of 16 bytes
		modData[pattern + (48*16) + i] = modData[pattern + i];
	modData[pattern + (15*16) + 15] = 0x48;    // row 15: pattern break to row 48
	modData[pattern + (63*16) + 14] = 0;       // row 63: no pattern break
}
raylib_Music music = raylib.LoadMusicStreamFromMemory(".mod", modData, modSize);
raylib.UnloadFileData(modData);
raylib.PlayMusicStream(music);

raylib_Wave waveFall = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/fall.wav");
raylib_Sound soundFall = raylib.LoadSoundFromWave(waveFall);
raylib.UnloadWave(waveFall);
raylib_Wave waveHurt = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hurt.wav");
raylib_Sound soundHurt = raylib.LoadSoundFromWave(waveHurt);
raylib.UnloadWave(waveHurt);

function playHurt() { raylib.PlaySound(soundHurt); }
function playFall() { raylib.PlaySound(soundFall); }

class Actor {
	float x;
	float y;
	float rotation;
	float rotationSpeed;
	bool visible;

	function Spin() {
		this.rotation = this.rotation + this.rotationSpeed;
		if (this.rotation > 360.0)
			this.rotation = this.rotation - 360.0;
		else if (this.rotation < 0.0)
			this.rotation = this.rotation + 360.0;
	}

	function Move() {
		float r = 3.0;
		float angle_rad = this.rotation * (MATH_PI / 180.0);
		this.x = this.x + (r * cruntime.cos(angle_rad));
		this.y = this.y + (r * cruntime.sin(angle_rad));
	}

	function IsOutside() : bool {
		bool result = IsPointInCircle(this.x, this.y, 488.0, 285.0, 250.0);
		return !result;
	}

	function IsInWarningZone() : bool {
		bool result = IsPointInCircle(this.x, this.y, 488.0, 285.0, 225.0);
		return !result;
	}
}
Actor[NR_BUGS] bugs = [ ];

function RestartGame() {
	gameStatus = "game running";
	for (i in 0..< NR_BUGS) {
		bugs[i].x = ((randomFloat() - 0.5) * 330.0) + 488.0;
		bugs[i].y = ((randomFloat() - 0.5) * 330.0) + 285.0;
		bugs[i].rotation = randomFloat() * 360.0;
		float rand = (randomFloat() - 0.5) * 12.0;
		if (rand < 0.0)
			rand = rand - 3.0;
		else
			rand = rand + 3.0;
		bugs[i].rotationSpeed = rand;
		bugs[i].visible = true;
	}
}
RestartGame();
gameStatus = "intro screen";

u32 writeColor = 0xffefefef;    // Raylib colors are 0xAABBGGRR.
function writeText(int x, int y, int fontSize, string text) {
	raylib.DrawText(text, x+2, y+2, fontSize, COLOR_BLACK);
	raylib.DrawText(text, x, y, fontSize, writeColor);
}

function writeCentered(int y, string text) {
	int textWidth = raylib.MeasureText(text, 30);
	writeText((SCREEN_WIDTH - textWidth) / 2, y, 30, text);
}

// Write the text on the left and on the right side of the screen.
function writeBothSides(int y, string text) {
	int textWidth = raylib.MeasureText(text, 20);
	writeText(10, y, 20, text);
	writeText(SCREEN_WIDTH - 10 - textWidth, y, 20, text);
}

function IntroScreenInformation() {
	writeColor = 0xffefefef;
	writeCentered(240, "Make the bugs eat eachother.");
	writeCentered(280, "Use Left Mousebutton to make them move.");
	writeCentered(320, "Press [space] to start.");
}

function GameOverInformation() {
	writeColor = 0xffefefef;
	writeCentered(240, "*** Game over ***");
	writeCentered(280, "A Bug escaped!");
	writeCentered(320, "Press [space] to restart.");
}

function NextLevelInformation() {
	writeColor = 0xff00efef;
	writeCentered(240, "Level Completed!");
	writeCentered(280, "Next level coming up...");
}


while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	if (raylib.IsKeyPressed(' ')) {
		if (gameStatus != "game running") {
			if (gameStatus == "intro screen") {
				gameStatus = "game running";
			} else {
				RestartGame();
			}
		}
	}

	bool mouseLeftPressed = raylib.IsMouseButtonDown(MOUSE_BUTTON_LEFT);

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	raylib.DrawTexture(woodTexture, 0, 0, COLOR_WHITE);

	bool warningNeeded = false;

	if (gameStatus == "game running" or gameStatus == "next level") {
		int frameCountMod20 = frameCount % 20;

		for (i in 0..< NR_BUGS) {
			if (bugs[i].visible) {
				if (frameCountMod20 > 10)
					drawBug(bug2Texture, bugs[i].x, bugs[i].y, bugs[i].rotation);
				else
					drawBug(bugTexture, bugs[i].x, bugs[i].y, bugs[i].rotation);

				if (gameStatus != "next level") {
					if (mouseLeftPressed)
						bugs[i].Move();
					else
						bugs[i].Spin();
				}

				if (bugs[i].IsOutside()) {
					gameStatus = "game over";
					playFall();
				}

				if (bugs[i].IsInWarningZone())
					warningNeeded = true;

				for (j in 0..< NR_BUGS) {
					if (j != i and bugs[j].visible) {
						if (IsPointInCircle(bugs[j].x, bugs[j].y, bugs[i].x, bugs[i].y, 25.0)) {
							bugs[j].visible = false;
							playHurt();
						}
					}
				}
			}
		}
	}

	if (warningNeeded) {
		writeColor = 0xff0000ef;
		writeBothSides(10, "Bug on Edge!");
		writeBothSides(30, "WARNING!");
		writeBothSides(510, "WARNING!");
		writeBothSides(530, "Bug on Edge!");
	}

	if (gameStatus == "intro screen")
		IntroScreenInformation();

	if (gameStatus == "game over")
		GameOverInformation();

	if (gameStatus == "next level")
		NextLevelInformation();

	int aantalBugs = 0;
	for (i in 0..< NR_BUGS) {
		if (bugs[i].visible)
			aantalBugs = aantalBugs + 1;
	}
	if (aantalBugs == 1 and gameStatus == "game running") {
		gameStatus = "next level";
		nextLevelCount = 0;
	}
	if (gameStatus == "next level") {
		nextLevelCount = nextLevelCount + 1;
		if (nextLevelCount == 180) {
			RestartGame();
		}
	}

	raylib.EndDrawing();
	frameCount++;
}

raylib.UnloadSound(soundFall);
raylib.UnloadSound(soundHurt);
raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.UnloadTexture(bugTexture);
raylib.UnloadTexture(bug2Texture);
raylib.UnloadTexture(woodTexture);
raylib.CloseWindow();
