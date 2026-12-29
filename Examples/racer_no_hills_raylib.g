
#template raylib

#include graphics_defines960x560.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #include msvcrt.g
#windows #dllalias cruntime msvcrt

#define MAX_PLAYER_SPEED 18.0
#define MAX_PLAYER_SPEED_ON_CLIP 2.0
#define ENEMY_ARRIVAL_SPEED 14.0
#define CURVATURE_MODIFICATION_SPEED 0.00025
#define PLAYER_ACCELERATION 0.07
#define PLAYER_DEACCELERATION 0.03
#define PLAYER_BREAKING 0.15
#define PLAYER_CLIP_HIT_BREAKING 0.20
#define PLAYER_STEERING 0.00008
#define PLAYER_MAX_STEERING 0.003


float[] track = [ 
	2000.0, 0.15,
	3000.0, 0.3,
	4000.0, 0.1,
	6000.0, 0.0,
	8000.0, -0.3 ];   // first value: distance, second: curvature
int trackSize = sizeof(track) / sizeof(float);
int trackPartIndex = 0;   // where we are within the track. Each part consists of 2 values (distance and curvature).
float trackDistance = track[trackSize-2];

u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);
int heightOfRoad = (SCREEN_HEIGHT / 8) * 5;
int restHeight = (SCREEN_HEIGHT / 8) * 3;
float space_y = 100.0;
float scale_y = 200.0;
int horizon = 20;
float speed = 0.0;
float curvature = 0.15;         // Curvature of the track
float playerDistance = 0.0;
float playerSteering = 0.0;
float playerPosition = 0.0;
float playerPositionDisplay = 0.0;
bool clipHitting = false;      // is the clip now touched?
float clipLeft = -0.5;
float clipRight = 0.5;


raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Racer");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();

// Raylib uses hard pixels and repeating textures by default. SDL3 smooths and clamps.
function smoothTexture(raylib_Texture2D sprite) {
	raylib.SetTextureFilter(sprite, TEXTURE_FILTER_BILINEAR);
	raylib.SetTextureWrap(sprite, TEXTURE_WRAP_CLAMP);
}

raylib_Texture2D pl1Texture = raylib.LoadTexture(GC_CurrentExeDir + "/image/racer_p1_38x75.png");
raylib_Texture2D pl2Texture = raylib.LoadTexture(GC_CurrentExeDir + "/image/racer_p2_37x76.png");
raylib_Texture2D pl3Texture = raylib.LoadTexture(GC_CurrentExeDir + "/image/racer_p3_54x75.png");
raylib_Texture2D pl7Texture = raylib.LoadTexture(GC_CurrentExeDir + "/image/racer_p7_37x76.png");
raylib_Texture2D pl8Texture = raylib.LoadTexture(GC_CurrentExeDir + "/image/racer_p8_54x75.png");
raylib_Texture2D backgroundTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/racer_background.png");
smoothTexture(pl1Texture);
smoothTexture(pl2Texture);
smoothTexture(pl3Texture);
smoothTexture(pl7Texture);
smoothTexture(pl8Texture);
smoothTexture(backgroundTexture);

// The road is drawn in the pixels array, which is copied to this texture every frame.
raylib_Image roadImage;
roadImage.data = pixels;
roadImage.width = SCREEN_WIDTH;
roadImage.height = SCREEN_HEIGHT;
roadImage.mipmaps = 1;
roadImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D roadTexture = raylib.LoadTextureFromImage(roadImage);

raylib_Rectangle srcRect = raylib_Rectangle(0.0f, 0.0f, 1.0f, 1.0f);
raylib_Rectangle destRect = raylib_Rectangle(0.0f, 0.0f, 1.0f, 1.0f);
raylib_Vector2 origin = raylib_Vector2(0.0f, 0.0f);

// Draw the whole texture, scaled to the given size.
function drawScaled(raylib_Texture2D sprite, float x, float y, float width, float height) {
	srcRect.width = sprite.width;
	srcRect.height = sprite.height;
	destRect.x = x;
	destRect.y = y;
	destRect.width = width;
	destRect.height = height;
	raylib.DrawTexturePro(sprite, srcRect, destRect, origin, 0.0f, COLOR_WHITE);
}

function writeText(int x, int y, string text) {
	raylib.DrawText(text, x+2, y, 10, COLOR_BLACK);
	raylib.DrawText(text, x, y, 10, 0xffe0e0e0);
}

function absFloat(float value) : float {
	if (value < 0.0) return 0.0 - value;
	return value;
}


class Actor {
	float distance;
	float x;
	float displayX;
	float speed;
	bool visible;

	function draw() {
		if not (this.visible) return;

		float relDistance = this.distance - playerDistance;

		if (relDistance > 800.0) return;

		float newY = (space_y * scale_y / relDistance) - horizon;
		float fMiddlePoint = 0.5 + ((curvature * relDistance) / 400.0);
		float fPerspective = newY / (SCREEN_HEIGHT_F / 2.0);
		float fRoadWidth = 0.1 + (fPerspective * 0.6);
		float fHalfRoadWidth = fRoadWidth / 2.0;
		int nLeftClip = (fMiddlePoint - fHalfRoadWidth) * SCREEN_WIDTH;
		int nRightClip = (fMiddlePoint + fHalfRoadWidth) * SCREEN_WIDTH;
		int diffClip = (this.x + 0.5) * (nRightClip - nLeftClip);

		float defaultSizeX = 38*2;
		float defaultSizeY = 75*2;

		pointer sprite = pl1Texture;

		if (curvature > 0.29) {
			sprite = pl3Texture;
			defaultSizeX = 54*2;
			defaultSizeY = 75*2;
		} else if (curvature > 0.09) {
			sprite = pl2Texture;
			defaultSizeX = 37*2;
			defaultSizeY = 76*2;
		} else if (curvature < -0.29) {
			sprite = pl8Texture;
			defaultSizeX = 53*2;
			defaultSizeY = 75*2;
		} else if (curvature < -0.09) {
			sprite = pl7Texture;
			defaultSizeX = 37*2;
			defaultSizeY = 76*2;
		}

		float special = 1.2;
		float sizeY = (defaultSizeY * 56.0) * special / relDistance;
		if (sizeY > defaultSizeY)
			sizeY = defaultSizeY;

		float sizeX = (defaultSizeX * 56.0) * special / relDistance;
		if (sizeX > defaultSizeX)
			sizeX = defaultSizeX;

		this.displayX = nLeftClip + diffClip;
		drawScaled(sprite, this.displayX, restHeight + newY - sizeY, sizeX, sizeY);
	}
	function resetDistance() {
		this.distance = playerDistance + 800.0;
	}
	function isHit() : bool {
		if not (this.visible) return false;

		float relDistance = this.distance - playerDistance;
		if (relDistance < 56.0 and (absFloat(this.displayX - playerPositionDisplay) < 50.0 ))
			return true;
		return false;
	}
}


Actor actor1;
actor1.visible = false;
actor1.x = -0.3;
actor1.speed = 12.0;
//actor1.distance = 55.9;
//actor1.speed = 0.0;

Actor actor2;
actor2.visible = false;
actor2.x = 0.3;
actor2.speed = 13.0;


function getRoadAngleForPlayer() : float {
	float lookupDistance = playerDistance;
	while (lookupDistance > trackDistance)
		lookupDistance = lookupDistance - trackDistance;

	if (track[trackPartIndex] - lookupDistance > 4000.0)
		trackPartIndex = 0;

	while (track[trackPartIndex] < lookupDistance) {
		trackPartIndex = trackPartIndex + 2;
		if (trackPartIndex >= trackSize)
			trackPartIndex = 0;
	}
	return track[trackPartIndex+1];
}


function UpdatePositions() {
	float targetCurvature = getRoadAngleForPlayer();
	if (curvature != targetCurvature) {
		if (curvature < targetCurvature) {
			curvature = curvature + (CURVATURE_MODIFICATION_SPEED * speed);
			if (curvature > targetCurvature)  curvature = targetCurvature;
		} else if (curvature > targetCurvature) {
			curvature = curvature - (CURVATURE_MODIFICATION_SPEED * speed);
			if (curvature < targetCurvature)  curvature = targetCurvature;
		}
	}
	if (absFloat(playerSteering) > 0.0002)
		playerPosition = playerPosition + playerSteering;

	playerPosition = playerPosition - ((curvature * speed) / 1000.0);

	// De player binnen het scherm houden.
	if (playerPosition < -0.49)
		playerPosition = -0.49;
	else if (playerPosition > 0.49)
		playerPosition = 0.49;
	
	// Bepalen of de player op een zijlijn rijdt.
	if (playerPosition < (clipLeft-0.03))
		clipHitting = true;
	else if (playerPosition > (clipRight+0.03))
		clipHitting = true;
	else
		clipHitting = false;

	if (actor1.visible) {
		actor1.distance = actor1.distance + actor1.speed;
		if (actor1.distance < playerDistance)
			actor1.resetDistance();
		if (speed > ENEMY_ARRIVAL_SPEED and actor1.distance > playerDistance + 1000.0)
			actor1.resetDistance();
		if (actor1.isHit())
			speed = 0.0;
	} else if (speed > ENEMY_ARRIVAL_SPEED) {
		actor1.visible = true;
		actor1.resetDistance();
	}
		
	if (actor2.visible) {
		actor2.distance = actor2.distance + actor2.speed;
		if (actor2.distance < playerDistance)
			actor2.resetDistance();
		if (speed > ENEMY_ARRIVAL_SPEED and actor2.distance > playerDistance + 1000.0)
			actor2.resetDistance();
		if (actor2.isHit())
			speed = 0.0;
	} else if (speed > ENEMY_ARRIVAL_SPEED) {
		actor2.visible = true;
		actor2.resetDistance();
	}
}


function DrawScreen() {
	// Raylib colors are 0xAABBGGRR.
	for (y in 0 ..< heightOfRoad) {
		float distance = space_y * scale_y / (y + horizon);

		float fPerspective = y / (SCREEN_HEIGHT_F / 2.0);

		float fRoadWidth = 0.1 + (fPerspective * 0.6);
		float fHalfRoadWidth = fRoadWidth / 2.0;
		float fClipWidth = fRoadWidth * 0.15;
		float fMiddenLijn = fRoadWidth * 0.01;

		float fMiddlePoint = 0.5 + ((curvature * distance) / 400.0);

		int nLeftGrass = (fMiddlePoint - fHalfRoadWidth - fClipWidth) * SCREEN_WIDTH;
		int nLeftClip = (fMiddlePoint - fHalfRoadWidth) * SCREEN_WIDTH;

		int nLeftLijn = (fMiddlePoint - fMiddenLijn) * SCREEN_WIDTH;
		int nRightLijn = (fMiddlePoint + fMiddenLijn) * SCREEN_WIDTH;

		int nRightClip = (fMiddlePoint + fHalfRoadWidth) * SCREEN_WIDTH;
		int nRightGrass = (fMiddlePoint + fHalfRoadWidth + fClipWidth) * SCREEN_WIDTH;

		if (y == heightOfRoad - 40) {
			clipLeft = (fMiddlePoint - fHalfRoadWidth) - 0.5;
			clipRight = (fMiddlePoint + fHalfRoadWidth) - 0.5;
		}

		int nRow = restHeight + y;
		int intDist = distance + playerDistance;
		bool lightGrass = (intDist % 100) > 50;
		bool lightClip = (intDist % 45) > 23;
		bool lightLijn = (intDist % 100) > 75;

		for (x in 0 ..< SCREEN_WIDTH) {
			if (x < nLeftGrass) {
				if (lightGrass)
					pixels[x, nRow] = 0xff9ceba0;  // light green
				else
					pixels[x, nRow] = 0xff58c15d;  // green
			} else if (x >= nLeftGrass and x < nLeftClip) {
				if (lightClip)
					pixels[x, nRow] = 0xfff1f1f1;  // white
				else
					pixels[x, nRow] = 0xff4947ac;  // red
			} else if (x >= nLeftClip and x < nLeftLijn) {
				pixels[x, nRow] = 0xff8f8f8f;      // grey
			} else if (x >= nLeftLijn and x < nRightLijn) {
				if (lightLijn)
					pixels[x, nRow] = 0xffe1e1e1;  // white
				else
					pixels[x, nRow] = 0xff8f8f8f;  // grey
			} else if (x >= nRightLijn and x < nRightClip) {
				pixels[x, nRow] = 0xff8f8f8f;      // grey
			} else if (x >= nRightClip and x < nRightGrass) {
				if (lightClip)
					pixels[x, nRow] = 0xfff1f1f1;  // white
				else
					pixels[x, nRow] = 0xff4947ac;  // red
			} else if (x >= nRightGrass and x < SCREEN_WIDTH) {
				if (lightGrass)
					pixels[x, nRow] = 0xff9ceba0;  // light green
				else
					pixels[x, nRow] = 0xff58c15d;  // green
			}
		}
	}
}


function DrawPlayer() {
	playerPositionDisplay = SCREEN_WIDTH_D2_F + (SCREEN_WIDTH_F * playerPosition) - 38.0;

	pointer sprite = pl1Texture;
	float sizeX = 38*2;
	float sizeY = 75*2;

	float picRange = PLAYER_MAX_STEERING / 3.0;

	if (playerSteering > PLAYER_MAX_STEERING - picRange) {
		sprite = pl3Texture;
		sizeX = 54*2;
		sizeY = 75*2;
	} else if (playerSteering > PLAYER_MAX_STEERING - (2*picRange)) {
		sprite = pl2Texture;
		sizeX = 37*2;
		sizeY = 76*2;
	} else if (playerSteering < -PLAYER_MAX_STEERING + picRange) {
		sprite = pl8Texture;
		sizeX = 53*2;
		sizeY = 75*2;
	} else if (playerSteering < -PLAYER_MAX_STEERING + (2*picRange)) {
		sprite = pl7Texture;
		sizeX = 37*2;
		sizeY = 76*2;
	}

	drawScaled(sprite, playerPositionDisplay, 400.0, sizeX, sizeY);
}

function PrintDebugInformation() {
	if (clipHitting)
		writeText(10, 14, "Clipping.");

	//if (speed > ENEMY_ARRIVAL_SPEED)
	//	writeText(10, 24, "Enemies arriving.");

	if (actor1.isHit())
		writeText(10, 24, "Hit!");
}

raylib_Music music = raylib.LoadMusicStream(GC_CurrentExeDir + "/sound/mod/bbc shake the world.mod");
raylib.PlayMusicStream(music);

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.UpdateMusicStream(music);

	if (raylib.IsKeyDown(KEY_UP)) {
		if (clipHitting) {
			if (speed < MAX_PLAYER_SPEED_ON_CLIP)   speed = speed + PLAYER_ACCELERATION;
		} else if (speed < MAX_PLAYER_SPEED)
			speed = speed + PLAYER_ACCELERATION;
		if (speed > MAX_PLAYER_SPEED)
			speed = MAX_PLAYER_SPEED;
	} else if (raylib.IsKeyDown(KEY_DOWN)) {
		if (speed > 0.0)  speed = speed - PLAYER_BREAKING;
		if (speed < 0.0)  speed = 0.0;
	} else {
		if (speed > 0.0)  speed = speed - PLAYER_DEACCELERATION;
		if (speed < 0.0)  speed = 0.0;
	}
	if (clipHitting and (speed > MAX_PLAYER_SPEED_ON_CLIP)) {
		if (speed > 0.0)  speed = speed - PLAYER_CLIP_HIT_BREAKING;
		if (speed < 0.0)  speed = 0.0;
	}
	playerDistance = playerDistance + speed;

	if (raylib.IsKeyDown(KEY_LEFT)) { 
		playerSteering = playerSteering - PLAYER_STEERING;
		if (playerSteering < -PLAYER_MAX_STEERING) playerSteering = -PLAYER_MAX_STEERING;
	} else {
		if (playerSteering < 0.0) {
			playerSteering = playerSteering + PLAYER_STEERING;
			if (playerSteering > 0.0)  playerSteering = 0.0;
		}
	}

	if (raylib.IsKeyDown(KEY_RIGHT)) {
		playerSteering = playerSteering + PLAYER_STEERING;
		if (playerSteering > PLAYER_MAX_STEERING) playerSteering = PLAYER_MAX_STEERING;
	} else {
		if (playerSteering > PLAYER_STEERING) {
			playerSteering = playerSteering - PLAYER_STEERING;
			if (playerSteering < 0.0)  playerSteering = 0.0;
		}
	}

	UpdatePositions();
	DrawScreen();
	raylib.UpdateTexture(roadTexture, pixels);

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);

	drawScaled(backgroundTexture, 0.0, 0.0, 960.0, 210.0);
	raylib.DrawTexture(roadTexture, 0, 0, COLOR_WHITE);

	actor1.draw();
	actor2.draw();
	DrawPlayer();

	PrintDebugInformation();

	raylib.EndDrawing();
}

raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();

raylib.UnloadTexture(pl1Texture);
raylib.UnloadTexture(pl2Texture);
raylib.UnloadTexture(pl3Texture);
raylib.UnloadTexture(pl7Texture);
raylib.UnloadTexture(pl8Texture);
raylib.UnloadTexture(backgroundTexture);
raylib.UnloadTexture(roadTexture);
raylib.ShowCursor();
raylib.CloseWindow();
cruntime.free(pixels);
