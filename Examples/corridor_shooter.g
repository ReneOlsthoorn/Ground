
// fps_raylib, ground version of raylib example "models_first_person_maze.c".
// Walk with W, A, S, D and look around with the mouse. Fire with the left mousebutton. Escape quits.
// The demons stand still until you take your first step, then they walk to you. Three bullets kill a demon, a miss leaves a bullet hole in the wall.
// When a demon touches you, it is game over and the spacebar starts a new game.
// One random wall tile is a blinding light. Touch it to escape, after that the spacebar starts a new game.

#template raylib
#library raylib raylib.dll raylib

#include graphics_defines1280x720.g

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt

// MAP_SCALE is the size of a map pixel in the minimap, MAP_MARGIN is the distance to the window border.
#define MAP_SCALE 4
#define MAP_MARGIN 20
// The player is a cylinder for the collision.
#define PLAYER_RADIUS 0.1

// The gun on the screen. Each picture in guns.png is 220x242 and is drawn two times larger.
#define GUN_WIDTH 220.0
#define GUN_HEIGHT 242.0
#define GUN_SCALE 2.0
#define GUN_X 610.0
#define GUN_Y 350.0
#define TIME_BETWEEN_SHOTS 0.12

#define NR_IMPACTS 64
#define NR_ENEMIES 20
#define ENEMY_SPEED 2.0
// Half of the width that a bullet can hit, the height that a bullet can hit and the size of one demonario.png pixel in the 3d world.
#define ENEMY_RADIUS 0.2
#define ENEMY_HEIGHT 0.6
#define ENEMY_PIXEL 0.0072
// The number of bullets that is needed to kill a demon and the time that a demon is red after a hit.
#define ENEMY_HEALTH 2
#define ENEMY_HIT_TIME 0.1
// The demon attacks from this distance and keeps walking until it touches the player.
#define ENEMY_ATTACK_DISTANCE 1.5
// Must be larger than the distance at which PlayerHitsEnemy() stops the player.
#define ENEMY_TOUCH_DISTANCE 0.5
#define ENEMY_SPAWN_DISTANCE 7
#define DEATH_FRAME_TIME 0.12
#define CORPSE_TIME 10.0

#define ENEMY_WALKING 0
#define ENEMY_ATTACKING 1
#define ENEMY_DEAD 2

// The escape tile is at least this number of steps away from the start position.
#define ESCAPE_MIN_DISTANCE 15
// The height in pixels of something with size 1.0 at distance 1.0: SCREEN_HEIGHT_D2 / tan(fovy / 2)
#define PROJECTION_SCALE 869.1

#define RL_QUADS 7

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Corridor Shooter");
raylib.InitAudioDevice();

// Define the camera to look into our 3d world. StartGame() sets the position and the target.
raylib_Camera3D camera;
camera.up_x = 0.0;
camera.up_y = 1.0;
camera.up_z = 0.0;
camera.fovy = 45.0;
camera.projection = CAMERA_PERSPECTIVE;

// Every white pixel in cubicmap.png is a wall
raylib_Image imCubicmap = raylib.LoadImage(GC_CurrentExeDir + "/image/cubicmap.png");
raylib_Texture2D texCubicmap = raylib.LoadTextureFromImage(imCubicmap);
int mapWidth = texCubicmap.width;
int mapHeight = texCubicmap.height;

raylib_Vector3 cubeSize;
cubeSize.x = 1.0;
cubeSize.y = 1.0;
cubeSize.z = 1.0;
raylib_Mesh mesh = raylib.GenMeshCubicmap(imCubicmap, cubeSize);
raylib_Model model = raylib.LoadModelFromMesh(mesh);

// Each side of a cube is mapped to one part of the texture atlas
raylib_Texture2D texAtlas = raylib.LoadTexture(GC_CurrentExeDir + "/image/cubicmap_atlas.png");
raylib.SetMaterialTexture(model.materials, MATERIAL_MAP_DIFFUSE, texAtlas);

// The map pixels are used for the collision detection
u32* mapPixels = raylib.LoadImageColors(imCubicmap);
raylib.UnloadImage(imCubicmap);

raylib_Vector3 mapPosition;
mapPosition.x = -16.0;
mapPosition.y = 0.0;
mapPosition.z = -8.0;

int minimapX = SCREEN_WIDTH - (mapWidth * MAP_SCALE) - MAP_MARGIN;
raylib_Vector2 minimapPosition;
minimapPosition.x = minimapX;
minimapPosition.y = MAP_MARGIN;

raylib_Vector2 playerPos;
raylib_Rectangle wall;
wall.width = 1.0;
wall.height = 1.0;
int playerCellX = 0;
int playerCellY = 0;

function UpdatePlayerCell() {
	playerPos.x = camera.position_x;
	playerPos.y = camera.position_z;

	// Ground rounds a float to the nearest int, so the "+ 0.5" of the C version is not needed.
	playerCellX = playerPos.x - mapPosition.x;
	playerCellY = playerPos.y - mapPosition.z;

	// Out-of-limits security check
	if (playerCellX < 0) { playerCellX = 0; }
	if (playerCellX >= mapWidth) { playerCellX = mapWidth - 1; }
	if (playerCellY < 0) { playerCellY = 0; }
	if (playerCellY >= mapHeight) { playerCellY = mapHeight - 1; }
}

function IsWall(int x, int y) : bool {
	if (x < 0 or x >= mapWidth or y < 0 or y >= mapHeight)
		return false;
	u32 pixel = mapPixels[y * mapWidth + x];
	return (pixel & 0xff) == 255;    // only check the red channel for a white pixel
}

// Only the cells around the player are checked
function PlayerHitsWall() : bool {
	bool hit = false;
	for (y in playerCellY-1 .. playerCellY+1) {
		for (x in playerCellX-1 .. playerCellX+1) {
			if (IsWall(x, y)) {
				wall.x = mapPosition.x - 0.5 + x;
				wall.y = mapPosition.z - 0.5 + y;
				if (raylib.CheckCollisionCircleRec(playerPos, PLAYER_RADIUS, wall))
					hit = true;
			}
		}
	}
	return hit;
}

raylib_Texture2D texGuns = raylib.LoadTexture(GC_CurrentExeDir + "/image/guns.png");
raylib_Texture2D texDemon = raylib.LoadTexture(GC_CurrentExeDir + "/image/demonario.png");

raylib_Wave waveShot = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hit.wav");
raylib_Sound soundShot = raylib.LoadSoundFromWave(waveShot);
raylib.UnloadWave(waveShot);
raylib_Wave waveHurt = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hurt.wav");
raylib_Sound soundHurt = raylib.LoadSoundFromWave(waveHurt);
raylib.UnloadWave(waveHurt);

function playShot() { raylib.PlaySound(soundShot); }
function playHurt() { raylib.PlaySound(soundHurt); }

// A white spot that fades out to the border. It gets a color when it is drawn as bullet hole, spark or smoke.
raylib_Image imSpot = raylib.GenImageGradientRadial(32, 32, 0.3, COLOR_WHITE, 0x00ffffff);
raylib_Texture2D texSpot = raylib.LoadTextureFromImage(imSpot);
raylib.UnloadImage(imSpot);

// The left side of the pictures in guns.png: holding the gun, small muzzle flash and large muzzle flash.
int[] gunFrameX = [ 169, 393, 618 ];
#define GUN_FRAME_Y 297.0

// The pictures in demonario.png: 0-3 is walking, 4-6 is attacking and 7-11 is dying.
int[] demonX = [ 21, 90, 158, 229,    20,  98, 174,    10, 102, 203, 299, 386 ];
int[] demonY = [  8,  9,  10,  13,   119, 121, 125,   224, 228, 245, 257, 288 ];
int[] demonW = [ 59, 59,  60,  61,    63,  63,  63,    71,  72,  76,  80,  90 ];
int[] demonH = [ 87, 84,  83,  82,    87,  87,  87,    93,  85,  70,  61,  32 ];

float frameTime = 0.0;

// All the game logic uses map coordinates: the center of map cell (3,5) is x=3.0 and z=5.0.
float playerX = 0.0;
float playerZ = 0.0;
// The direction in which the player looks. (viewX, viewZ) has length 1, viewSlope is the height difference per distance.
float viewX = 0.0;
float viewZ = 0.0;
float viewSlope = 0.0;

function UpdateView() {
	playerX = camera.position_x - mapPosition.x;
	playerZ = camera.position_z - mapPosition.z;
	float dx = camera.target_x - camera.position_x;
	float dy = camera.target_y - camera.position_y;
	float dz = camera.target_z - camera.position_z;
	float length = cruntime.sqrt(dx*dx + dz*dz);
	if (length > 0.0001) {
		viewX = dx / length;
		viewZ = dz / length;
		viewSlope = dy / length;
	}
}

// Follows a line through the map until it hits a wall. The direction must have length 1.
float rayDistance = 0.0;
float rayNormalX = 0.0;
float rayNormalZ = 0.0;
function CastRay(float x, float z, float dirX, float dirZ) {
	int cellX = x;
	int cellZ = z;
	int stepX = 1;
	int stepZ = 1;
	float deltaX = 1000000.0;    // distance on the line between two vertical cell borders
	float deltaZ = 1000000.0;
	float nextX = 1000000.0;     // distance on the line to the next vertical cell border
	float nextZ = 1000000.0;

	if (dirX > 0.000001) {
		deltaX = 1.0 / dirX;
		nextX = (cellX + 0.5 - x) * deltaX;
	} else if (dirX < -0.000001) {
		stepX = -1;
		deltaX = -1.0 / dirX;
		nextX = (x - cellX + 0.5) * deltaX;
	}
	if (dirZ > 0.000001) {
		deltaZ = 1.0 / dirZ;
		nextZ = (cellZ + 0.5 - z) * deltaZ;
	} else if (dirZ < -0.000001) {
		stepZ = -1;
		deltaZ = -1.0 / dirZ;
		nextZ = (z - cellZ + 0.5) * deltaZ;
	}

	rayDistance = 0.0;
	for (i in 0..< mapWidth + mapHeight) {
		if (nextX < nextZ) {
			rayDistance = nextX;
			nextX = nextX + deltaX;
			cellX = cellX + stepX;
			rayNormalX = 0.0 - stepX;
			rayNormalZ = 0.0;
		} else {
			rayDistance = nextZ;
			nextZ = nextZ + deltaZ;
			cellZ = cellZ + stepZ;
			rayNormalX = 0.0;
			rayNormalZ = 0.0 - stepZ;
		}
		if (IsWall(cellX, cellZ))
			return;
	}
}

// Is there no wall between the point and the player?
function SeesPlayer(float x, float z) : bool {
	float dx = playerX - x;
	float dz = playerZ - z;
	float length = cruntime.sqrt(dx*dx + dz*dz);
	if (length < 0.001)
		return true;
	CastRay(x, z, dx / length, dz / length);
	return (rayDistance >= length);
}

// The number of steps from each map cell to the player, -1 is unreachable. The demons use it to walk around the walls.
int* distances = cruntime.calloc(mapWidth * mapHeight, sizeof(int));
int* cellQueue = cruntime.calloc(mapWidth * mapHeight, sizeof(int));
int queueEnd = 0;
int distancesCellX = -1;
int distancesCellY = -1;

function AddToQueue(int x, int y, int distance) {
	if (x < 0 or x >= mapWidth or y < 0 or y >= mapHeight)
		return;
	int cell = y * mapWidth + x;
	if (distances[cell] != -1 or IsWall(x, y))
		return;
	distances[cell] = distance;
	cellQueue[queueEnd] = cell;
	queueEnd++;
}

function UpdateDistances() {
	if (playerCellX == distancesCellX and playerCellY == distancesCellY)
		return;
	distancesCellX = playerCellX;
	distancesCellY = playerCellY;

	for (i in 0..< mapWidth * mapHeight)
		distances[i] = -1;
	queueEnd = 0;
	AddToQueue(playerCellX, playerCellY, 0);
	int needle = 0;
	while (needle < queueEnd) {
		int cell = cellQueue[needle];
		int x = cell % mapWidth;
		int y = cell / mapWidth;
		int distance = distances[cell] + 1;
		AddToQueue(x + 1, y, distance);
		AddToQueue(x - 1, y, distance);
		AddToQueue(x, y + 1, distance);
		AddToQueue(x, y - 1, distance);
		needle++;
	}
}

// Draws a part of the texture on a rectangle in the 3d world. (ux,uy,uz) goes from the center to the right side,
// (vx,vy,vz) goes from the center to the top. The texture coordinates are 0.0 to 1.0.
float texLeft = 0.0;
float texTop = 0.0;
float texRight = 1.0;
float texBottom = 1.0;
float quadX = 0.0;
float quadY = 0.0;
float quadZ = 0.0;
function DrawQuad(float ux, float uy, float uz, float vx, float vy, float vz) {
	float x = quadX + mapPosition.x;
	float y = quadY + mapPosition.y;
	float z = quadZ + mapPosition.z;
	raylib.rlTexCoord2f(texLeft, texBottom);
	raylib.rlVertex3f(x - ux - vx, y - uy - vy, z - uz - vz);
	raylib.rlTexCoord2f(texRight, texBottom);
	raylib.rlVertex3f(x + ux - vx, y + uy - vy, z + uz - vz);
	raylib.rlTexCoord2f(texRight, texTop);
	raylib.rlVertex3f(x + ux + vx, y + uy + vy, z + uz + vz);
	raylib.rlTexCoord2f(texLeft, texTop);
	raylib.rlVertex3f(x - ux + vx, y - uy + vy, z - uz + vz);
}

// A quad that is turned to the player and stays upright.
function DrawSprite(float halfWidth, float halfHeight) {
	DrawQuad(0.0 - viewZ * halfWidth, 0.0, viewX * halfWidth, 0.0, halfHeight, 0.0);
}


// The place where a bullet hits a wall, the floor or the ceiling.
class Impact {
	bool visible;
	float x;
	float y;
	float z;
	float normalX;
	float normalY;
	float normalZ;
	float age;
}
Impact[NR_IMPACTS] impacts = [ ];
int impactNeedle = 0;    // the oldest bullet hole is replaced

function AddImpact(float x, float y, float z, float normalX, float normalY, float normalZ) {
	// Just in front of the wall, else the hole and the wall are fighting for the same pixels.
	impacts[impactNeedle].x = x + normalX * 0.005;
	impacts[impactNeedle].y = y + normalY * 0.005;
	impacts[impactNeedle].z = z + normalZ * 0.005;
	impacts[impactNeedle].normalX = normalX;
	impacts[impactNeedle].normalY = normalY;
	impacts[impactNeedle].normalZ = normalZ;
	impacts[impactNeedle].age = 0.0;
	impacts[impactNeedle].visible = true;
	impactNeedle = (impactNeedle + 1) % NR_IMPACTS;
}

function UpdateImpacts() {
	for (i in 0..< NR_IMPACTS)
		impacts[i].age = impacts[i].age + frameTime;
}

function UseWholeTexture() {
	texLeft = 0.0;
	texTop = 0.0;
	texRight = 1.0;
	texBottom = 1.0;
}

function DrawBulletHoles() {
	float size = 0.03;
	UseWholeTexture();
	raylib.rlSetTexture(texSpot.id);
	raylib.rlBegin(RL_QUADS);
	raylib.rlColor4ub(15, 12, 10, 255);
	for (i in 0..< NR_IMPACTS) {
		if (impacts[i].visible) {
			quadX = impacts[i].x;
			quadY = impacts[i].y;
			quadZ = impacts[i].z;
			if (impacts[i].normalY == 0.0)
				DrawQuad(impacts[i].normalZ * size, 0.0, 0.0 - impacts[i].normalX * size, 0.0, size, 0.0);
			else
				DrawQuad(size, 0.0, 0.0, 0.0, 0.0, 0.0 - impacts[i].normalY * size);
		}
	}
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}

// A short spark, followed by a bit of smoke that goes up.
function DrawSparks() {
	UseWholeTexture();
	raylib.rlSetTexture(texSpot.id);
	raylib.rlBegin(RL_QUADS);
	for (i in 0..< NR_IMPACTS) {
		float age = impacts[i].age;
		if (impacts[i].visible and age < 0.5) {
			quadX = impacts[i].x + impacts[i].normalX * 0.05;
			quadY = impacts[i].y + impacts[i].normalY * 0.05 + age * 0.2;
			quadZ = impacts[i].z + impacts[i].normalZ * 0.05;
			if (age < 0.08) {
				raylib.rlColor4ub(255, 190, 60, 255);
				DrawSprite(0.07, 0.07);
			} else {
				int alpha = (0.5 - age) * 300.0;
				raylib.rlColor4ub(190, 180, 170, alpha);
				DrawSprite(0.04 + age * 0.12, 0.04 + age * 0.12);
			}
		}
	}
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}


class Enemy {
	float x;
	float z;
	int state;
	float stateTime;    // seconds in the current state
	int health;
	float hitTime;      // the demon is red when this is larger than 0.0

	function SetState(int newState) {
		if (this.state != newState) {
			this.state = newState;
			this.stateTime = 0.0;
		}
	}

	function PictureNr() : int {
		int nr = 0;
		if (this.state == ENEMY_WALKING) {
			nr = this.stateTime * 6.0;
			return nr % 4;
		}
		if (this.state == ENEMY_ATTACKING) {
			nr = this.stateTime * 5.0;
			return 4 + (nr % 3);
		}
		nr = this.stateTime / DEATH_FRAME_TIME;
		if (nr > 4) { nr = 4; }
		return 7 + nr;
	}
}
Enemy[NR_ENEMIES] enemies = [ ];

function DistanceToPlayer(int nr) : float {
	float dx = playerX - enemies[nr].x;
	float dz = playerZ - enemies[nr].z;
	return cruntime.sqrt(dx*dx + dz*dz);
}

// Place the enemy on a random cell that the player can reach, but does not see.
function SpawnEnemy(int nr) {
	int x = 0;
	int y = 0;
	bool found = false;
	int tries = 0;
	while (!found and tries < 1000) {
		x = raylib.GetRandomValue(0, mapWidth - 1);
		y = raylib.GetRandomValue(0, mapHeight - 1);
		if (distances[y * mapWidth + x] >= ENEMY_SPAWN_DISTANCE) {
			// When it is hard to find a hidden cell, a visible cell is also allowed.
			if (tries > 500 or !SeesPlayer(x, y))
				found = true;
		}
		tries++;
	}
	if (!found)
		return;    // next frame a new try
	enemies[nr].x = x;
	enemies[nr].z = y;
	enemies[nr].state = ENEMY_WALKING;
	enemies[nr].health = ENEMY_HEALTH;
	enemies[nr].hitTime = 0.0;
	enemies[nr].stateTime = nr * 0.1;    // not all the demons walk in the same rhythm
}

// An enemy waits for an other enemy that is in front of him.
function IsPlaceTaken(int nr, float x, float z) : bool {
	float ownDistance = DistanceToPlayer(nr);
	for (i in 0..< NR_ENEMIES) {
		if (i != nr and enemies[i].state != ENEMY_DEAD) {
			float dx = enemies[i].x - x;
			float dz = enemies[i].z - z;
			if ((dx*dx + dz*dz) < 0.25 and DistanceToPlayer(i) < ownDistance)
				return true;
		}
	}
	return false;
}

float walkToX = 0.0;
float walkToZ = 0.0;

// Walk to the neighbour cell which is the closest to the player.
function ChooseNextCell(int nr) {
	int cellX = enemies[nr].x;
	int cellY = enemies[nr].z;
	int bestX = cellX;
	int bestY = cellY;
	int best = distances[cellY * mapWidth + cellX];
	for (i in 0..3) {
		int x = cellX;
		int y = cellY;
		if (i == 0) { x = x + 1; }
		if (i == 1) { x = x - 1; }
		if (i == 2) { y = y + 1; }
		if (i == 3) { y = y - 1; }
		if (x >= 0 and x < mapWidth and y >= 0 and y < mapHeight) {
			int distance = distances[y * mapWidth + x];
			if (distance >= 0 and distance < best) {
				best = distance;
				bestX = x;
				bestY = y;
			}
		}
	}
	walkToX = bestX;
	walkToZ = bestY;
}

// There must be enough space on both sides of the enemy to walk in a straight line to the player.
function CanWalkStraight(float x, float z, float dirX, float dirZ, float distance) : bool {
	float sideX = dirZ * ENEMY_RADIUS;
	float sideZ = dirX * ENEMY_RADIUS;
	int cellX = x + sideX;
	int cellZ = z - sideZ;
	if (IsWall(cellX, cellZ))
		return false;
	CastRay(x + sideX, z - sideZ, dirX, dirZ);
	if (rayDistance < distance)
		return false;
	cellX = x - sideX;
	cellZ = z + sideZ;
	if (IsWall(cellX, cellZ))
		return false;
	CastRay(x - sideX, z + sideZ, dirX, dirZ);
	return (rayDistance >= distance);
}

function MoveEnemy(int nr) {
	float x = enemies[nr].x;
	float z = enemies[nr].z;
	float distance = DistanceToPlayer(nr);
	if (distance < ENEMY_ATTACK_DISTANCE and SeesPlayer(x, z))
		enemies[nr].SetState(ENEMY_ATTACKING);
	else
		enemies[nr].SetState(ENEMY_WALKING);
	if (distance < 0.001)
		return;

	float dirX = (playerX - x) / distance;
	float dirZ = (playerZ - z) / distance;
	float walkDistance = distance;
	if (!CanWalkStraight(x, z, dirX, dirZ, distance)) {
		ChooseNextCell(nr);
		dirX = walkToX - x;
		dirZ = walkToZ - z;
		walkDistance = cruntime.sqrt(dirX*dirX + dirZ*dirZ);
		if (walkDistance < 0.001)
			return;
		dirX = dirX / walkDistance;
		dirZ = dirZ / walkDistance;
	}

	float step = ENEMY_SPEED * frameTime;
	if (step > walkDistance) { step = walkDistance; }
	float newX = x + dirX * step;
	float newZ = z + dirZ * step;
	if (IsPlaceTaken(nr, newX, newZ)) {
		// Try to walk around the other enemy
		if (nr % 2 == 0) { step = 0.0 - step; }
		newX = x + dirZ * step;
		newZ = z - dirX * step;
		int cellX = newX + dirZ * step * 10.0;
		int cellZ = newZ - dirX * step * 10.0;
		if (IsWall(cellX, cellZ) or IsPlaceTaken(nr, newX, newZ))
			return;
	}
	enemies[nr].x = newX;
	enemies[nr].z = newZ;
}

// The enemies wait until the player has moved for the first time in this game.
bool playerHasMoved = false;

function UpdateEnemies() {
	for (i in 0..< NR_ENEMIES) {
		if (playerHasMoved or enemies[i].state == ENEMY_DEAD)
			enemies[i].stateTime = enemies[i].stateTime + frameTime;
		enemies[i].hitTime = enemies[i].hitTime - frameTime;
		if (enemies[i].state == ENEMY_DEAD) {
			if (enemies[i].stateTime > CORPSE_TIME)
				SpawnEnemy(i);
		} else if (playerHasMoved) {
			MoveEnemy(i);
		}
	}
}

function EnemyTouchesPlayer() : bool {
	for (i in 0..< NR_ENEMIES) {
		if (enemies[i].state != ENEMY_DEAD and DistanceToPlayer(i) < ENEMY_TOUCH_DISTANCE) {
			if (SeesPlayer(enemies[i].x, enemies[i].z))
				return true;
		}
	}
	return false;
}

// The player cannot walk through a living enemy, but can always walk away from it.
function PlayerHitsEnemy() : bool {
	float newX = camera.position_x - mapPosition.x;
	float newZ = camera.position_z - mapPosition.z;
	for (i in 0..< NR_ENEMIES) {
		if (enemies[i].state != ENEMY_DEAD) {
			float dx = enemies[i].x - newX;
			float dz = enemies[i].z - newZ;
			float newDistance = cruntime.sqrt(dx*dx + dz*dz);
			if (newDistance < 0.4 and newDistance < DistanceToPlayer(i))
				return true;
		}
	}
	return false;
}

int[NR_ENEMIES] drawOrder = [ ];
float[NR_ENEMIES] enemyDepth = [ ];

function DrawEnemies() {
	// The pictures are partly transparent, so the enemy that is the furthest away must be drawn first.
	for (i in 0..< NR_ENEMIES) {
		enemyDepth[i] = (enemies[i].x - playerX) * viewX + (enemies[i].z - playerZ) * viewZ;
		int place = i;
		while (place > 0) {
			int other = drawOrder[place - 1];
			if (enemyDepth[other] >= enemyDepth[i])
				break;
			drawOrder[place] = other;
			place = place - 1;
		}
		drawOrder[place] = i;
	}

	raylib.rlSetTexture(texDemon.id);
	raylib.rlBegin(RL_QUADS);
	for (i in 0..< NR_ENEMIES) {
		int nr = drawOrder[i];
		if (enemyDepth[nr] > 0.0) {
			if (enemies[nr].hitTime > 0.0)
				raylib.rlColor4ub(255, 80, 80, 255);
			else
				raylib.rlColor4ub(255, 255, 255, 255);
			int picture = enemies[nr].PictureNr();
			float left = demonX[picture];
			float top = demonY[picture];
			float width = demonW[picture];
			float height = demonH[picture];
			texLeft = left / texDemon.width;
			texTop = top / texDemon.height;
			texRight = (left + width) / texDemon.width;
			texBottom = (top + height) / texDemon.height;
			quadX = enemies[nr].x;
			quadY = height * ENEMY_PIXEL / 2.0;    // the feet are on the floor
			quadZ = enemies[nr].z;
			DrawSprite(width * ENEMY_PIXEL / 2.0, height * ENEMY_PIXEL / 2.0);
		}
	}
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}


float timeSinceShot = 10.0;

// The bullet goes to the crosshair in the center of the screen. It hits the closest enemy, or else the wall.
function FireBullet() {
	float height = camera.position_y;
	CastRay(playerX, playerZ, viewX, viewZ);
	float hitDistance = rayDistance;
	int hitEnemy = -1;
	for (i in 0..< NR_ENEMIES) {
		if (enemies[i].state != ENEMY_DEAD) {
			float dx = enemies[i].x - playerX;
			float dz = enemies[i].z - playerZ;
			float forward = dx * viewX + dz * viewZ;
			float sideways = dx * viewZ - dz * viewX;
			float bulletHeight = height + viewSlope * forward;
			if (forward > 0.0 and forward < hitDistance and sideways > -ENEMY_RADIUS and sideways < ENEMY_RADIUS
				and bulletHeight > 0.0 and bulletHeight < ENEMY_HEIGHT) {
				hitDistance = forward;
				hitEnemy = i;
			}
		}
	}
	if (hitEnemy >= 0) {
		enemies[hitEnemy].health = enemies[hitEnemy].health - 1;
		enemies[hitEnemy].hitTime = ENEMY_HIT_TIME;
		if (enemies[hitEnemy].health <= 0)
			enemies[hitEnemy].SetState(ENEMY_DEAD);
		playHurt();
		return;
	}

	// The floor is at height 0.0 and the ceiling at 1.0
	float hitHeight = height + viewSlope * hitDistance;
	if (hitHeight < 0.0) {
		hitDistance = (0.0 - height) / viewSlope;
		AddImpact(playerX + viewX * hitDistance, 0.0, playerZ + viewZ * hitDistance, 0.0, 1.0, 0.0);
	} else if (hitHeight > 1.0) {
		hitDistance = (1.0 - height) / viewSlope;
		AddImpact(playerX + viewX * hitDistance, 1.0, playerZ + viewZ * hitDistance, 0.0, -1.0, 0.0);
	} else {
		AddImpact(playerX + viewX * hitDistance, hitHeight, playerZ + viewZ * hitDistance, rayNormalX, 0.0, rayNormalZ);
	}
}

// Keep the left mousebutton down to continue firing.
function UpdateGun() {
	timeSinceShot = timeSinceShot + frameTime;
	if (raylib.IsMouseButtonDown(MOUSE_BUTTON_LEFT) and timeSinceShot >= TIME_BETWEEN_SHOTS) {
		timeSinceShot = 0.0;
		playShot();
		FireBullet();
	}
}

raylib_Rectangle gunSource = raylib_Rectangle(0.0f, 0.0f, 0.0f, 0.0f);
raylib_Rectangle gunDest = raylib_Rectangle(0.0f, 0.0f, 0.0f, 0.0f);
raylib_Vector2 gunOrigin = raylib_Vector2(0.0f, 0.0f);

function DrawGun() {
	int picture = 0;
	float recoil = 0.0;
	if (timeSinceShot < 0.035) {
		picture = 1;
		recoil = 6.0;
	} else if (timeSinceShot < 0.08) {
		picture = 2;
		recoil = 12.0;
	}
	gunSource.x = gunFrameX[picture];
	gunSource.y = GUN_FRAME_Y;
	gunSource.width = GUN_WIDTH;
	gunSource.height = GUN_HEIGHT;
	gunDest.x = GUN_X + recoil;
	gunDest.y = GUN_Y + recoil;
	gunDest.width = GUN_WIDTH * GUN_SCALE;
	gunDest.height = GUN_HEIGHT * GUN_SCALE;
	raylib.DrawTexturePro(texGuns, gunSource, gunDest, gunOrigin, 0.0, COLOR_WHITE);
}

function DrawCrosshair() {
	raylib.DrawRectangle(SCREEN_WIDTH_D2 - 12, SCREEN_HEIGHT_D2 - 1, 8, 2, COLOR_GREEN);
	raylib.DrawRectangle(SCREEN_WIDTH_D2 + 4, SCREEN_HEIGHT_D2 - 1, 8, 2, COLOR_GREEN);
	raylib.DrawRectangle(SCREEN_WIDTH_D2 - 1, SCREEN_HEIGHT_D2 - 12, 2, 8, COLOR_GREEN);
	raylib.DrawRectangle(SCREEN_WIDTH_D2 - 1, SCREEN_HEIGHT_D2 + 4, 2, 8, COLOR_GREEN);
}

// The escape tile is the side of a wall. (escapeX, escapeZ) is the open cell in front of it and
// (escapeNormalX, escapeNormalZ) is the direction from the wall to that open cell.
int escapeX = -1;
int escapeZ = -1;
int escapeNormalX = 0;
int escapeNormalZ = 0;
float escapeGlow = 0.0;    // 0.0 is not visible, 1.0 is fully visible
bool escaped = false;
bool gameOver = false;
float endTime = 0.0;    // seconds since the escape or the game over

raylib_Image imGlow = raylib.GenImageGradientRadial(256, 256, 0.0, COLOR_WHITE, 0x00ffffff);
raylib_Texture2D texGlow = raylib.LoadTextureFromImage(imGlow);
raylib.UnloadImage(imGlow);

// Choose a random wall tile that the player can reach.
function ChooseEscapeTile() {
	escapeX = -1;
	escapeZ = -1;
	bool found = false;
	int tries = 0;
	while (!found and tries < 20000) {
		int x = raylib.GetRandomValue(0, mapWidth - 1);
		int z = raylib.GetRandomValue(0, mapHeight - 1);
		int side = raylib.GetRandomValue(0, 3);
		int normalX = 0;
		int normalZ = 0;
		if (side == 0) { normalX = 1; }
		if (side == 1) { normalX = -1; }
		if (side == 2) { normalZ = 1; }
		if (side == 3) { normalZ = -1; }
		// In a small map, a tile close to the player is also allowed.
		int minDistance = ESCAPE_MIN_DISTANCE;
		if (tries > 10000) { minDistance = 0; }
		if (distances[z * mapWidth + x] >= minDistance and IsWall(x - normalX, z - normalZ)) {
			escapeX = x;
			escapeZ = z;
			escapeNormalX = normalX;
			escapeNormalZ = normalZ;
			found = true;
		}
		tries++;
	}
}

// The cell is the place of the player before the last step, so the tile cannot be touched from the other side of the wall.
function PlayerTouchesEscape(int cellX, int cellY) : bool {
	if (cellX != escapeX or cellY != escapeZ)
		return false;
	wall.x = mapPosition.x - 0.5 + escapeX - escapeNormalX;
	wall.y = mapPosition.z - 0.5 + escapeZ - escapeNormalZ;
	return raylib.CheckCollisionCircleRec(playerPos, PLAYER_RADIUS, wall);
}

// The glow comes and goes smoothly when the tile appears from behind a corner.
function UpdateEscapeGlow() {
	float wanted = 0.0;
	if (escapeX >= 0) {
		if (SeesPlayer(escapeX - escapeNormalX * 0.45, escapeZ - escapeNormalZ * 0.45))
			wanted = 1.0;
	}
	escapeGlow = escapeGlow + (wanted - escapeGlow) * frameTime * 10.0;
}

// The white tile itself. It is a bit in front of the wall, so it also covers the bullet holes.
function DrawEscapeTile() {
	if (escapeX < 0)
		return;
	// Only use the white center of the texture
	texLeft = 0.5;
	texTop = 0.5;
	texRight = 0.5;
	texBottom = 0.5;
	quadX = escapeX - escapeNormalX * 0.47;
	quadY = 0.5;
	quadZ = escapeZ - escapeNormalZ * 0.47;
	raylib.rlSetTexture(texSpot.id);
	raylib.rlBegin(RL_QUADS);
	raylib.rlColor4ub(255, 255, 255, 255);
	DrawQuad(escapeNormalZ * 0.5, 0.0, 0.0 - escapeNormalX * 0.5, 0.0, 0.5, 0.0);
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}

raylib_Rectangle glowSource = raylib_Rectangle(0.0f, 0.0f, 256.0f, 256.0f);
raylib_Rectangle glowDest = raylib_Rectangle(0.0f, 0.0f, 0.0f, 0.0f);

function DrawGlow(float screenX, float screenY, float size, int alpha) {
	u32 color = (alpha << 24) | 0xffffff;
	glowDest.x = screenX - size * 0.5;
	glowDest.y = screenY - size * 0.5;
	glowDest.width = size;
	glowDest.height = size;
	raylib.DrawTexturePro(texGlow, glowSource, glowDest, gunOrigin, 0.0, color);
}

// The light shines over everything on the screen. Close to the tile, the player sees almost nothing but white.
function DrawEscapeGlow() {
	if (escapeX < 0 or escapeGlow < 0.01)
		return;
	float dx = escapeX - escapeNormalX * 0.47 - playerX;
	float dy = 0.5 - camera.position_y;
	float dz = escapeZ - escapeNormalZ * 0.47 - playerZ;
	float forward = dx * viewX + dz * viewZ;
	float sideways = dz * viewX - dx * viewZ;
	float length = cruntime.sqrt(1.0 + viewSlope * viewSlope);
	float depth = (forward + dy * viewSlope) / length;
	if (depth < 0.05)
		return;    // the tile is behind the player
	float up = (dy - forward * viewSlope) / length;
	float scale = PROJECTION_SCALE / depth;
	float screenX = SCREEN_WIDTH_D2 + sideways * scale;
	float screenY = SCREEN_HEIGHT_D2 - up * scale;

	float size = 300.0 + 3.0 * scale;
	if (size > 6000.0) { size = 6000.0; }
	int alpha = escapeGlow * 230.0;
	DrawGlow(screenX, screenY, size, alpha);
	DrawGlow(screenX, screenY, size * 0.5, alpha);

	// Looking into the light also makes the whole screen white
	float distance = cruntime.sqrt(dx*dx + dy*dy + dz*dz);
	float facing = depth / distance;
	float blinding = escapeGlow * facing * facing * 2.0 / (distance + 1.0);
	if (blinding > 0.85) { blinding = 0.85; }
	alpha = blinding * 255.0;
	u32 color = (alpha << 24) | 0xffffff;
	raylib.DrawRectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT, color);
}

function DrawCenteredText(string text, int y, int fontSize, u32 color) {
	int width = raylib.MeasureText(text, fontSize);
	raylib.DrawText(text, SCREEN_WIDTH_D2 - width / 2, y, fontSize, color);
}

// The screen becomes white in half a second, with the message on top of it.
function DrawEscapedScreen() {
	int alpha = 255;
	if (endTime < 0.5) { alpha = endTime * 510.0; }
	u32 color = (alpha << 24) | 0xffffff;
	raylib.DrawRectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT, color);
	DrawCenteredText("You have escaped.", 290, 80, COLOR_BLACK);
	DrawCenteredText("Press space to play again", 400, 30, COLOR_BLACK);
}

// The screen becomes dark red, the demon is still visible behind the message.
function DrawGameOverScreen() {
	int alpha = 190;
	if (endTime < 0.5) { alpha = endTime * 380.0; }
	u32 color = (alpha << 24) | 0x000050;    // the red channel is the lowest byte
	raylib.DrawRectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT, color);
	DrawCenteredText("Game over", 290, 80, COLOR_WHITE);
	DrawCenteredText("Press space to try again", 400, 30, COLOR_WHITE);
}

function StartGame() {
	camera.position_x = 0.2;
	camera.position_y = 0.4;
	camera.position_z = 0.2;
	camera.target_x = 0.185;
	camera.target_y = 0.4;
	camera.target_z = 0.0;

	UpdatePlayerCell();
	UpdateView();
	UpdateDistances();
	for (i in 0..< NR_ENEMIES)
		SpawnEnemy(i);
	for (i in 0..< NR_IMPACTS)
		impacts[i].visible = false;
	ChooseEscapeTile();
	escapeGlow = 0.0;
	escaped = false;
	gameOver = false;
	playerHasMoved = false;
	endTime = 0.0;
	timeSinceShot = 1.0;
}

// Everything that moves during the game.
f32 oldX;
f32 oldY;
f32 oldZ;
function UpdateGame() {
	oldX = camera.position_x;
	oldY = camera.position_y;
	oldZ = camera.position_z;

	int oldCellX = playerCellX;
	int oldCellY = playerCellY;

	raylib.UpdateCamera(&camera, CAMERA_FIRST_PERSON);

	UpdatePlayerCell();
	if (PlayerTouchesEscape(oldCellX, oldCellY))
		escaped = true;
	if (PlayerHitsWall() or PlayerHitsEnemy()) {
		// The target moves back together with the position, else the aim of the gun changes when you walk against a wall.
		camera.target_x = camera.target_x - camera.position_x + oldX;
		camera.target_y = camera.target_y - camera.position_y + oldY;
		camera.target_z = camera.target_z - camera.position_z + oldZ;
		camera.position_x = oldX;
		camera.position_y = oldY;
		camera.position_z = oldZ;
		UpdatePlayerCell();
	}
	// Looking around with the mouse does not change the position, so only walking wakes up the enemies.
	if (camera.position_x != oldX or camera.position_z != oldZ)
		playerHasMoved = true;

	UpdateView();
	UpdateDistances();
	UpdateEnemies();
	UpdateGun();
	UpdateImpacts();
	UpdateEscapeGlow();
	if (!escaped and EnemyTouchesPlayer())
		gameOver = true;
}

StartGame();

raylib.DisableCursor();
raylib.SetTargetFPS(60);

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	frameTime = raylib.GetFrameTime();
	if (frameTime > 0.05) { frameTime = 0.05; }

	if (escaped or gameOver) {
		endTime = endTime + frameTime;
		if (raylib.IsKeyPressed(' '))
			StartGame();
	} else {
		UpdateGame();
	}

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_RAYWHITE);

	raylib.BeginMode3D(camera);
	raylib.DrawModel(model, mapPosition, 1.0, COLOR_WHITE);
	DrawBulletHoles();
	DrawEscapeTile();
	DrawEnemies();
	DrawSparks();
	raylib.EndMode3D();

	DrawEscapeGlow();
	if (escaped) {
		DrawEscapedScreen();
	} else if (gameOver) {
		DrawGameOverScreen();
	} else {
		DrawGun();
		DrawCrosshair();
	}

	// Draw the minimap with the player as a red block
	/*
	raylib.DrawTextureEx(texCubicmap, minimapPosition, 0.0, MAP_SCALE, COLOR_WHITE);
	raylib.DrawRectangleLines(minimapX, MAP_MARGIN, mapWidth * MAP_SCALE, mapHeight * MAP_SCALE, COLOR_GREEN);
	raylib.DrawRectangle(minimapX + playerCellX * MAP_SCALE, MAP_MARGIN + playerCellY * MAP_SCALE, MAP_SCALE, MAP_SCALE, COLOR_RED);
	raylib.DrawFPS(10, 10);
	raylib.DrawText("Ground", 100, 100, 60, COLOR_BLACK);
	*/

	raylib.EndDrawing();
}

raylib.UnloadImageColors(mapPixels);
raylib.UnloadTexture(texCubicmap);
raylib.UnloadTexture(texAtlas);
raylib.UnloadTexture(texGuns);
raylib.UnloadTexture(texDemon);
raylib.UnloadTexture(texSpot);
raylib.UnloadTexture(texGlow);
cruntime.free(distances);
cruntime.free(cellQueue);
raylib.UnloadModel(model);
raylib.UnloadSound(soundShot);
raylib.UnloadSound(soundHurt);
raylib.CloseAudioDevice();
raylib.CloseWindow();
