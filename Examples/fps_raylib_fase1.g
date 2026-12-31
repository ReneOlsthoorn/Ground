
// fps_raylib, ground version of raylib example "models_first_person_maze.c".
// Walk with W, A, S, D and look around with the mouse. Escape quits.

#template raylib

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

// MAP_SCALE is the size of a map pixel in the minimap, MAP_MARGIN is the distance to the window border.
#define MAP_SCALE 4
#define MAP_MARGIN 20
// The player is a cylinder for the collision.
#define PLAYER_RADIUS 0.1

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "First person maze");

// Define the camera to look into our 3d world
raylib_Camera3D camera;
camera.position_x = 0.2;
camera.position_y = 0.4;
camera.position_z = 0.2;
camera.target_x = 0.185;
camera.target_y = 0.4;
camera.target_z = 0.0;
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

raylib.DisableCursor();
raylib.SetTargetFPS(60);

f32 oldX;
f32 oldY;
f32 oldZ;

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	oldX = camera.position_x;
	oldY = camera.position_y;
	oldZ = camera.position_z;

	raylib.UpdateCamera(&camera, CAMERA_FIRST_PERSON);

	UpdatePlayerCell();
	if (PlayerHitsWall()) {
		camera.position_x = oldX;
		camera.position_y = oldY;
		camera.position_z = oldZ;
	}

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_RAYWHITE);

	raylib.BeginMode3D(camera);
	raylib.DrawModel(model, mapPosition, 1.0, COLOR_WHITE);
	raylib.EndMode3D();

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
raylib.UnloadModel(model);
raylib.CloseWindow();
