
#template sdl3

#include graphics_defines960x560.g
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library sdl3_mixer SDL3_mixer.dll SDL3_mixer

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
#define PLAYER_ROAD_DISTANCE 56.0       // distance between the camera and the wheels of the player
#define HIT_DEPTH 12.0                  // how far behind the wheels of the player a hit still counts
#define CLIP_CHECK_DISTANCE 60.6        // distance at which the sidelines are checked for the player
#define ROAD_WIDTH 46.0
#define ROAD_NEAR_DISTANCE 40.0
#define ROAD_DRAW_DISTANCE 2000.0
#define ENEMY_MAX_X 0.38                // how far an enemy moves from the middle of the road (0.5 is the sideline)


float[] track = [ 
	2000.0, 0.15,
	3000.0, 0.3,
	4000.0, 0.1,
	6000.0, 0.0,
	8000.0, -0.3 ];   // first value: distance, second: curvature
int trackSize = sizeof(track) / sizeof(float);
int trackPartIndex = 0;   // where we are within the track. Each part consists of 2 values (distance and curvature).
float trackDistance = track[trackSize-2];

// The hills are a separate loop, so the combination of curves and hills keeps changing.
// First value: distance, second: height of the road at that distance. The road flows smoothly from height to height.
// The camera is 100.0 above the road. The last height must be 0.0, because the loop starts at 0.0.
float[] hills = [
	800.0, 0.0,
	2000.0, 330.0,
	3100.0, 60.0,
	4000.0, 240.0,
	4900.0, 40.0,
	5800.0, 220.0,
	6600.0, 220.0,
	8300.0, 750.0,
	9100.0, 750.0,
	10300.0, 400.0,
	11200.0, 560.0,
	12600.0, 130.0,
	13400.0, 130.0,
	14400.0, 330.0,
	15600.0, 0.0,
	16400.0, 0.0 ];
int hillsSize = sizeof(hills) / sizeof(float);
float hillsDistance = hills[hillsSize-2];
float cameraHeight = 0.0;
float[SCREEN_HEIGHT] rowDistance = [] asm;   // the road distance that is visible on each screen row. 0.0 is sky.

u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
int frameCount = 0;
bool StatusRunning = true;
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


sdl3.SDL_Init(g.SDL_INIT_VIDEO | g.SDL_INIT_AUDIO);
ptr window = sdl3.SDL_CreateWindow("Racer", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, SCREEN_WIDTH, SCREEN_HEIGHT);
sdl3.SDL_SetRenderVSync(renderer, 1);
sdl3.SDL_HideCursor();

byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
int pitch = SCREEN_LINESIZE;
f32[4] destRect = [];
f32[4] srcRect = [];

ptr pl1Surface = sdl3_image.IMG_Load("image/racer_p1_38x75.png");
if (pl1Surface == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_INFORMATION, "Message", "The file cannot be found!", null); return; }
ptr pl1Texture = sdl3.SDL_CreateTextureFromSurface(renderer, pl1Surface);
if (pl1Texture == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_INFORMATION, "Message", "Texture not available!", null); return; }
sdl3.SDL_DestroySurface(pl1Surface);

ptr pl2Surface = sdl3_image.IMG_Load("image/racer_p2_37x76.png");
ptr pl2Texture = sdl3.SDL_CreateTextureFromSurface(renderer, pl2Surface);
sdl3.SDL_DestroySurface(pl2Surface);

ptr pl3Surface = sdl3_image.IMG_Load("image/racer_p3_54x75.png");
ptr pl3Texture = sdl3.SDL_CreateTextureFromSurface(renderer, pl3Surface);
sdl3.SDL_DestroySurface(pl3Surface);

ptr pl7Surface = sdl3_image.IMG_Load("image/racer_p7_37x76.png");
ptr pl7Texture = sdl3.SDL_CreateTextureFromSurface(renderer, pl7Surface);
sdl3.SDL_DestroySurface(pl7Surface);

ptr pl8Surface = sdl3_image.IMG_Load("image/racer_p8_54x75.png");
ptr pl8Texture = sdl3.SDL_CreateTextureFromSurface(renderer, pl8Surface);
sdl3.SDL_DestroySurface(pl8Surface);

ptr backgroundSurface = sdl3_image.IMG_Load("image/racer_background.png");
ptr backgroundTexture = sdl3.SDL_CreateTextureFromSurface(renderer, backgroundSurface);
sdl3.SDL_DestroySurface(backgroundSurface);

function writeText(ptr renderer, float x, float y, string text) {
	f32 scale = 1.0;
	sdl3.SDL_SetRenderScale(renderer, scale, scale);
	f32 theX = x;
	f32 theY = y;
	sdl3.SDL_SetRenderDrawColor(renderer, 0x00, 0x00, 0x00, 0xff);
	sdl3.SDL_RenderDebugText(renderer, theX+2.0, theY, text);
	sdl3.SDL_SetRenderDrawColor(renderer, 0xe0, 0xe0, 0xe0, 0xff);
	sdl3.SDL_RenderDebugText(renderer, theX, theY, text);
}


// The height of the road at a distance, measured from the start of the game.
function getRoadHeight(float distance) : float {
	int rounds = distance / hillsDistance;
	float lookupDistance = distance - (rounds * hillsDistance);
	if (lookupDistance < 0.0)       // the conversion to int rounds to the nearest number
		lookupDistance = lookupDistance + hillsDistance;

	float startDistance = 0.0;
	float startHeight = 0.0;
	int i = 0;
	while (i < hillsSize - 2 and hills[i] < lookupDistance) {
		startDistance = hills[i];
		startHeight = hills[i+1];
		i = i + 2;
	}
	float part = (lookupDistance - startDistance) / (hills[i] - startDistance);
	float smoothPart = part * part * (3.0 - (2.0 * part));     // ease in and out
	return startHeight + ((hills[i+1] - startHeight) * smoothPart);
}

// The screen row of the road at a distance from the camera. This is where the hills come from.
function getRoadRow(float relDistance) : float {
	float heightDifference = cameraHeight - getRoadHeight(playerDistance + relDistance);
	return (restHeight - horizon) + (heightDifference * scale_y / relDistance);
}

// The middle and width of the road only depend on the distance, not on the hills. Range is 0.0 to 1.0 (screen width).
function getRoadMiddle(float relDistance) : float {
	return 0.5 + ((curvature * relDistance) / 400.0);
}

function getRoadWidth(float relDistance) : float {
	return ROAD_WIDTH / relDistance;
}


class Actor {
	float distance;
	float x;
	float displayX;
	float speed;
	float swingAngle;
	float swingSpeed;
	bool visible;

	// Move from left to right and back over the road.
	function swing() {
		this.swingAngle = this.swingAngle + this.swingSpeed;
		if (this.swingAngle > MATH_2PI)
			this.swingAngle = this.swingAngle - MATH_2PI;
		this.x = sdl3.SDL_sin(this.swingAngle) * ENEMY_MAX_X;
	}

	function draw() {
		if not (this.visible) return;

		float relDistance = this.distance - playerDistance;

		if (relDistance > 800.0 or relDistance < 1.0) return;

		float roadRow = getRoadRow(relDistance);
		float roadX = getRoadMiddle(relDistance) + (this.x * getRoadWidth(relDistance));

		float defaultSizeX = 38*2;
		float defaultSizeY = 75*2;

		pointer texturePtr = pl1Texture;

		// Lean into the curve and into the direction of the swing.
		float lean = curvature + (sdl3.SDL_cos(this.swingAngle) * 0.15);

		if (lean > 0.29) {
			texturePtr = pl3Texture;
			defaultSizeX = 54*2;
			defaultSizeY = 75*2;
		} else if (lean > 0.09) {
			texturePtr = pl2Texture;
			defaultSizeX = 37*2;
			defaultSizeY = 76*2;
		} else if (lean < -0.29) {
			texturePtr = pl8Texture;
			defaultSizeX = 54*2;
			defaultSizeY = 75*2;
		} else if (lean < -0.09) {
			texturePtr = pl7Texture;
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

		this.displayX = (roadX * SCREEN_WIDTH_F) - (sizeX / 2.0);

		// Everything below hillRow is road that is closer than this actor. So, a hill can hide (a part of) the actor.
		int hillRow = SCREEN_HEIGHT;
		while (hillRow > 0 and rowDistance[hillRow-1] > 0.0 and rowDistance[hillRow-1] < relDistance)
			hillRow = hillRow - 1;

		float topRow = roadRow - sizeY;
		float visibleSizeY = sizeY;
		if (roadRow > hillRow + 1.0 and hillRow < SCREEN_HEIGHT)
			visibleSizeY = hillRow - topRow;
		if (visibleSizeY <= 0.0) return;

		srcRect[0] = 0;
		srcRect[1] = 0;
		srcRect[2] = defaultSizeX / 2.0;
		srcRect[3] = (defaultSizeY / 2.0) * (visibleSizeY / sizeY);
		destRect[0] = this.displayX;
		destRect[1] = topRow;
		destRect[2] = sizeX;
		destRect[3] = visibleSizeY;

		sdl3.SDL_RenderTextureRotated(renderer, texturePtr, srcRect, destRect, 0.0, null, g.SDL_FLIP_NONE);
	}
	function resetDistance() {
		this.distance = playerDistance + 800.0;
	}
	function isHit() : bool {
		if not (this.visible) return false;

		float relDistance = this.distance - playerDistance;
		if (relDistance >= PLAYER_ROAD_DISTANCE or relDistance <= PLAYER_ROAD_DISTANCE - HIT_DEPTH)
			return false;

		// Compare the middle of both motorcycles, in pixels.
		float enemyX = (getRoadMiddle(relDistance) + (this.x * getRoadWidth(relDistance))) * SCREEN_WIDTH_F;
		float playerX = (0.5 + playerPosition) * SCREEN_WIDTH_F;
		if (sdl3.SDL_fabs(enemyX - playerX) < 50.0)
			return true;
		return false;
	}
}


Actor actor1;
actor1.visible = false;
actor1.x = 0.0;
actor1.swingAngle = 4.0;     // start at the left side
actor1.swingSpeed = 0.010;
actor1.speed = 12.0;
//actor1.distance = 55.9;
//actor1.speed = 0.0;

Actor actor2;
actor2.visible = false;
actor2.x = 0.0;
actor2.swingAngle = 1.0;     // start at the right side
actor2.swingSpeed = 0.014;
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
	if (sdl3.SDL_fabs(playerSteering) > 0.0002)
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
		actor1.swing();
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
		actor2.swing();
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


// Walk over the road from the camera to the horizon and remember which distance is visible on each screen row.
// A row that is already used by a closer piece of road is not overwritten, so hills hide the road behind them.
function CalculateRoadRows() {
	cameraHeight = getRoadHeight(playerDistance + PLAYER_ROAD_DISTANCE) + space_y;

	for (i in 0 ..< SCREEN_HEIGHT)
		rowDistance[i] = 0.0;

	int row = SCREEN_HEIGHT - 1;           // first row that is not used yet
	float nearDistance = ROAD_NEAR_DISTANCE;
	float nearRow = getRoadRow(nearDistance);

	while (nearDistance < ROAD_DRAW_DISTANCE and row >= 0) {
		float farDistance = nearDistance * 1.02;
		float farRow = getRoadRow(farDistance);
		float rowF = row;
		while (rowF >= farRow and row >= 0) {
			// 1/distance is linear on the screen.
			float part = (nearRow - rowF) / (nearRow - farRow);
			float inverse = (1.0 / nearDistance) + (part * ((1.0 / farDistance) - (1.0 / nearDistance)));
			rowDistance[row] = 1.0 / inverse;
			row = row - 1;
			rowF = row;
		}
		nearDistance = farDistance;
		nearRow = farRow;
	}
}


function DrawScreen() {
	CalculateRoadRows();

	float fClipMiddle = getRoadMiddle(CLIP_CHECK_DISTANCE);
	float fClipHalfWidth = getRoadWidth(CLIP_CHECK_DISTANCE) / 2.0;
	clipLeft = (fClipMiddle - fClipHalfWidth) - 0.5;
	clipRight = (fClipMiddle + fClipHalfWidth) - 0.5;

	for (nRow in 0 ..< SCREEN_HEIGHT) {
		float distance = rowDistance[nRow];
		if (distance == 0.0) {
			for (x in 0 ..< SCREEN_WIDTH)
				pixels[x, nRow] = 0x00000000;      // transparent, so the background is visible
			continue;
		}

		float fRoadWidth = getRoadWidth(distance);
		float fHalfRoadWidth = fRoadWidth / 2.0;
		float fClipWidth = fRoadWidth * 0.15;
		float fMiddenLijn = fRoadWidth * 0.01;

		float fMiddlePoint = getRoadMiddle(distance);

		int nLeftGrass = (fMiddlePoint - fHalfRoadWidth - fClipWidth) * SCREEN_WIDTH;
		int nLeftClip = (fMiddlePoint - fHalfRoadWidth) * SCREEN_WIDTH;

		int nLeftLijn = (fMiddlePoint - fMiddenLijn) * SCREEN_WIDTH;
		int nRightLijn = (fMiddlePoint + fMiddenLijn) * SCREEN_WIDTH;

		int nRightClip = (fMiddlePoint + fHalfRoadWidth) * SCREEN_WIDTH;
		int nRightGrass = (fMiddlePoint + fHalfRoadWidth + fClipWidth) * SCREEN_WIDTH;

		int intDist = distance + playerDistance;
		bool lightGrass = (intDist % 100) > 50;
		bool lightClip = (intDist % 45) > 23;
		bool lightLijn = (intDist % 100) > 75;

		for (x in 0 ..< SCREEN_WIDTH) {
			if (x < nLeftGrass) {
				if (lightGrass)
					pixels[x, nRow] = 0xffa0eb9c;  // light green
				else
					pixels[x, nRow] = 0xff5dc158;  // green
			} else if (x >= nLeftGrass and x < nLeftClip) {
				if (lightClip)
					pixels[x, nRow] = 0xfff1f1f1;  // white
				else
					pixels[x, nRow] = 0xffac4749;  // red
			} else if (x >= nLeftClip and x < nLeftLijn) {
				pixels[x, nRow] = 0xff8f8f8f;      // grey
			} else if (x >= nLeftLijn and x < nRightLijn) {
				if (lightLijn)
					pixels[x, nRow] = 0xffe1e1e1;  // white
				else
					pixels[x, nRow] = 0xff8f8f8f;  // red
			} else if (x >= nRightLijn and x < nRightClip) {
				pixels[x, nRow] = 0xff8f8f8f;      // grey
			} else if (x >= nRightClip and x < nRightGrass) {
				if (lightClip)
					pixels[x, nRow] = 0xfff1f1f1;  // white
				else
					pixels[x, nRow] = 0xffac4749;  // red
			} else if (x >= nRightGrass and x < SCREEN_WIDTH) {
				if (lightGrass)
					pixels[x, nRow] = 0xffa0eb9c;  // light green
				else
					pixels[x, nRow] = 0xff5dc158;  // green
			}
		}
	}
}


function DrawPlayer() {
	playerPositionDisplay = SCREEN_WIDTH_D2_F + (SCREEN_WIDTH_F * playerPosition) - 38.0;
	destRect[0] = playerPositionDisplay;
	destRect[1] = 400.0;

	pointer texturePtr = pl1Texture;
	destRect[2] = 38*2;
	destRect[3] = 75*2;

	float picRange = PLAYER_MAX_STEERING / 3.0;

	if (playerSteering > PLAYER_MAX_STEERING - picRange) {
		texturePtr = pl3Texture;
		destRect[2] = 54*2;
		destRect[3] = 75*2;
	} else if (playerSteering > PLAYER_MAX_STEERING - (2*picRange)) {
		texturePtr = pl2Texture;
		destRect[2] = 37*2;
		destRect[3] = 76*2;
	} else if (playerSteering < -PLAYER_MAX_STEERING + picRange) {
		texturePtr = pl8Texture;
		destRect[2] = 53*2;
		destRect[3] = 75*2;
	} else if (playerSteering < -PLAYER_MAX_STEERING + (2*picRange)) {
		texturePtr = pl7Texture;
		destRect[2] = 37*2;
		destRect[3] = 76*2;
	}

	sdl3.SDL_RenderTextureRotated(renderer, texturePtr, null, destRect, 0.0, null, g.SDL_FLIP_NONE);
}

function PrintDebugInformation() {
	if (clipHitting)
		writeText(renderer, 10.0, 14.0, "Clipping.");

	//if (speed > ENEMY_ARRIVAL_SPEED)
	//	writeText(renderer, 10.0, 24.0, "Enemies arriving.");

	if (actor1.isHit())
		writeText(renderer, 10.0, 24.0, "Hit!");
}

#include soundtracker.g
SoundtrackerInit("sound/mod/bbc shake the world.mod");

while (StatusRunning)
{
	f32 snelheid = (speed / 10.0) + 1.0;
	//soloud.Soloud_setRelativePlaySpeed(soloudObject, handle_enginesound, snelheid);    // Play a bit slower; 1.0f is normal

	while (sdl3.SDL_PollEvent(&event[0])) {
		if (*eventType == g.SDL_EVENT_QUIT)
			StatusRunning = false;

		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE)
				StatusRunning = false;
		}
	}

	u8* keyState = sdl3.SDL_GetKeyboardState(null);
	if (keyState[g.SDL_SCANCODE_UP]) {
		if (clipHitting) {
			if (speed < MAX_PLAYER_SPEED_ON_CLIP)   speed = speed + PLAYER_ACCELERATION;
		} else if (speed < MAX_PLAYER_SPEED)
			speed = speed + PLAYER_ACCELERATION;
		if (speed > MAX_PLAYER_SPEED)
			speed = MAX_PLAYER_SPEED;
	} else if (keyState[g.SDL_SCANCODE_DOWN]) {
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

	if (keyState[g.SDL_SCANCODE_LEFT]) { 
		playerSteering = playerSteering - PLAYER_STEERING;
		if (playerSteering < -PLAYER_MAX_STEERING) playerSteering = -PLAYER_MAX_STEERING;
	} else {
		if (playerSteering < 0.0) {
			playerSteering = playerSteering + PLAYER_STEERING;
			if (playerSteering > 0.0)  playerSteering = 0.0;
		}
	}

	if (keyState[g.SDL_SCANCODE_RIGHT]) {
		playerSteering = playerSteering + PLAYER_STEERING;
		if (playerSteering > PLAYER_MAX_STEERING) playerSteering = PLAYER_MAX_STEERING;
	} else {
		if (playerSteering > PLAYER_STEERING) {
			playerSteering = playerSteering - PLAYER_STEERING;
			if (playerSteering < 0.0)  playerSteering = 0.0;
		}
	}

	// Behind a hilltop the sky continues below the background image, in the lowest color of that image.
	sdl3.SDL_SetRenderDrawColor(renderer, 0x60, 0xc8, 0xf8, 0xff);
	sdl3.SDL_RenderClear(renderer);
	destRect[0] = 0;  destRect[1] = 0; destRect[2] = 960; destRect[3] = 210;
	sdl3.SDL_RenderTextureRotated(renderer, backgroundTexture, null, destRect, 0.0, null, g.SDL_FLIP_NONE);

	sdl3.SDL_LockTexture(texture, null, &pixels, &pitch);
	g.[pixels_p] = pixels;

	UpdatePositions();
	DrawScreen();

	sdl3.SDL_UnlockTexture(texture);
	sdl3.SDL_RenderTexture(renderer, texture, null, null);

	// Draw the enemy that is the farthest away first.
	if (actor1.distance > actor2.distance) {
		actor1.draw();
		actor2.draw();
	} else {
		actor2.draw();
		actor1.draw();
	}
	DrawPlayer();

	PrintDebugInformation();

	sdl3.SDL_RenderPresent(renderer);

	frameCount++;
}

SoundtrackerFree();

sdl3.SDL_ShowCursor();
sdl3.SDL_DestroyTexture(pl1Texture);
sdl3.SDL_DestroyTexture(pl2Texture);
sdl3.SDL_DestroyTexture(pl3Texture);
sdl3.SDL_DestroyTexture(pl7Texture);
sdl3.SDL_DestroyTexture(pl8Texture);
sdl3.SDL_DestroyTexture(backgroundTexture);
sdl3.SDL_DestroyTexture(texture);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
