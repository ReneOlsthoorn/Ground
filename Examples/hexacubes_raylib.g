
#template raylib

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

#define TEXTURE_WIDTH 120
#define TEXTURE_HEIGHT 100
#define RL_TRIANGLES 4

// The low-level functions of raylib (rlgl) can draw triangles with a texture.
dll raylib function rlBegin(int mode);
dll raylib function rlEnd();
dll raylib function rlSetTexture(u32 id);
dll raylib function rlColor4ub(int r, int g, int b, int a);
dll raylib function rlTexCoord2f(f32 x, f32 y);
dll raylib function rlVertex2f(f32 x, f32 y);

u32[TEXTURE_WIDTH, TEXTURE_HEIGHT] pixels = [] asm;

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Hexacubes");
raylib.SetTargetFPS(60);
raylib.HideCursor();

class Vertex {
	f32 posX;
	f32 posY;
	f32 texX;
	f32 texY;
}

#define NR_VERTICES 18
Vertex[NR_VERTICES] verts = [ ];

function SetVertexTex() {
	float start = 0.00;
	for (i in 0 ..< (NR_VERTICES / 3)) {
		int index = i*3;
		verts[index].texX = 0.0;
		verts[index].texY = start;
		start = start + 0.01;
		verts[index+1].texX = 0.0;
		verts[index+1].texY = start;
		verts[index+2].texX = 1.0;
		verts[index+2].texY = start;
	}
}
SetVertexTex();

function SetVertexPosition(int startX, int startY) {
	verts[0].posX = startX;
	verts[0].posY = startY + 100;
	verts[1].posX = startX;
	verts[1].posY = startY + 300;
	verts[2].posX = startX + 200;
	verts[2].posY = startY + 200;

	verts[3].posX = startX + 200;
	verts[3].posY = startY;
	verts[4].posX = startX;
	verts[4].posY = startY + 100;
	verts[5].posX = startX + 200;
	verts[5].posY = startY + 200;

	verts[6].posX = startX + 400;
	verts[6].posY = startY + 100;
	verts[7].posX = startX + 200;
	verts[7].posY = startY;
	verts[8].posX = startX + 200;
	verts[8].posY = startY + 200;

	verts[9].posX = startX + 400;
	verts[9].posY = startY + 300;
	verts[10].posX = startX + 400;
	verts[10].posY = startY + 100;
	verts[11].posX = startX + 200;
	verts[11].posY = startY + 200;

	verts[12].posX = startX + 200;
	verts[12].posY = startY + 400;
	verts[13].posX = startX + 400;
	verts[13].posY = startY + 300;
	verts[14].posX = startX + 200;
	verts[14].posY = startY + 200;

	verts[15].posX = startX;
	verts[15].posY = startY + 300;
	verts[16].posX = startX + 200;
	verts[16].posY = startY + 400;
	verts[17].posX = startX + 200;
	verts[17].posY = startY + 200;
}
SetVertexPosition(0, 0);

float textureOffset = 0.0;

function UpdateVertexTex() {
	verts[0].texX = 0.0 + textureOffset;
	verts[1].texX = 0.0 + textureOffset;
	verts[2].texX = 1.0 + textureOffset;

	verts[3].texX = 0.0 + textureOffset;
	verts[4].texX = 0.0 + textureOffset;
	verts[5].texX = 1.0 + textureOffset;

	verts[6].texX = 0.0 + textureOffset;
	verts[7].texX = 0.0 + textureOffset;
	verts[8].texX = 1.0 + textureOffset;

	verts[9].texX = 0.0 + textureOffset;
	verts[10].texX = 0.0 + textureOffset;
	verts[11].texX = 1.0 + textureOffset;

	verts[12].texX = 0.0 + textureOffset;
	verts[13].texX = 0.0 + textureOffset;
	verts[14].texX = 1.0 + textureOffset;

	verts[15].texX = 0.0 + textureOffset;
	verts[16].texX = 0.0 + textureOffset;
	verts[17].texX = 1.0 + textureOffset;
}

function Init() {
	int part;
	for (x in 0..< 120) {
		part = x % 40;
		if (part >= 20) {
			pixels[x, 0] = 0xff989898;
			pixels[x, 1] = 0xffffffff;
			pixels[x, 2] = 0xffffffff;
			pixels[x, 3] = 0xff000000;
			pixels[x, 4] = 0xff000000;
			pixels[x, 5] = 0xff989898;
		}
		else {
			pixels[x, 0] = 0xff000000;
			pixels[x, 1] = 0xff000000;
			pixels[x, 2] = 0xff989898;
			pixels[x, 3] = 0xff989898;
			pixels[x, 4] = 0xffffffff;
			pixels[x, 5] = 0xffffffff;
		}
	}
}

Init();

raylib_Image patternImage;
patternImage.data = pixels;
patternImage.width = TEXTURE_WIDTH;
patternImage.height = TEXTURE_HEIGHT;
patternImage.mipmaps = 1;
patternImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D texture = raylib.LoadTextureFromImage(patternImage);
raylib.SetTextureFilter(texture, TEXTURE_FILTER_POINT);
raylib.SetTextureWrap(texture, TEXTURE_WRAP_REPEAT);    // the texture offset moves past the edge

// The corners of each triangle must be counterclockwise, otherwise raylib does not draw it.
function RenderHexagon(int startX, int startY) {
	SetVertexPosition(startX, startY);
	raylib.rlBegin(RL_TRIANGLES);
	raylib.rlSetTexture(texture.id);
	raylib.rlColor4ub(255, 255, 255, 255);
	for (i in 0 ..< NR_VERTICES) {
		raylib.rlTexCoord2f(verts[i].texX, verts[i].texY);
		raylib.rlVertex2f(verts[i].posX, verts[i].posY);
	}
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}

function RenderObjectLine(int startX, int startY) {
	RenderHexagon(startX, startY);
	RenderHexagon(startX+400, startY);
	RenderHexagon(startX+800, startY);
	RenderHexagon(startX+1200, startY);
}

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	textureOffset = textureOffset + 0.002;
	if (textureOffset > 1.0)
		textureOffset = textureOffset - 1.0;
	UpdateVertexTex();

	raylib.BeginDrawing();
	raylib.ClearBackground(COLOR_BLACK);
	RenderObjectLine(-200, -150);
	RenderObjectLine(0, 150);
	RenderObjectLine(-200, 450);

	raylib.EndDrawing();
}

raylib.UnloadTexture(texture);
raylib.ShowCursor();
raylib.CloseWindow();
