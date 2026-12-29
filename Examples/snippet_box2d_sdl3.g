
#template sdl3

#include graphics_defines960x560.g
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library box2d libbox2d.dll box2d

#define NR_BALLS 12
#define PIXELS_PER_METER 32
#define B2_PI 3.141592653

sdl3.SDL_Init(g.SDL_INIT_VIDEO);
ptr window = sdl3.SDL_CreateWindow("Box2d physics engine usage", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
sdl3.SDL_SetRenderVSync(renderer, 1);

byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
bool StatusRunning = true;
f32[4] ballSrcRectVoetbal = [0,0,32,32];
f32[4] destRect = [];

ptr tennisSurface = sdl3_image.IMG_Load("image/playfield1024.png");
if (tennisSurface == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }

ptr tenniscourtTexture = sdl3.SDL_CreateTextureFromSurface(renderer, tennisSurface);
if (tenniscourtTexture == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }
sdl3.SDL_DestroySurface(tennisSurface);

ptr ballSurface = sdl3_image.IMG_Load("image/3balls_32.png");
if (ballSurface == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }

ptr ballTexture = sdl3.SDL_CreateTextureFromSurface(renderer, ballSurface);
if (ballTexture == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }
sdl3.SDL_DestroySurface(ballSurface);


function b2MakeRot(f32 radians) : b2Rot {
	b2CosSin cs = box2d.b2ComputeCosSin(radians);
	b2Rot result;
	result.c = cs.cosine;
	result.s = cs.sine;
	return result;
}


b2WorldDef worldDef = box2d.b2DefaultWorldDef();
worldDef.gravity.x = 0.0f;
worldDef.gravity.y = -15.0f;
b2WorldId world = box2d.b2CreateWorld(worldDef);


b2BodyDef ground1Def = box2d.b2DefaultBodyDef();
ground1Def.position.x = 10.0f;
ground1Def.position.y = 1.0f;
b2Rot rot1 = b2MakeRot(-15.0f * B2_PI / 180.0f);
ground1Def.rotation.c = rot1.c;
ground1Def.rotation.s = rot1.s;
b2BodyId ground1 = box2d.b2CreateBody(world, ground1Def);


b2BodyDef ground2Def = box2d.b2DefaultBodyDef();
ground2Def.position.x = 30.0f;
ground2Def.position.y = 4.0f;
b2Rot rot2 = b2MakeRot(15.0f * B2_PI / 180.0f);
ground2Def.rotation.c = rot2.c;
ground2Def.rotation.s = rot2.s;
b2BodyId ground2 = box2d.b2CreateBody(world, &ground2Def);

b2Polygon groundBox = box2d.b2MakeBox(40.0f, 1.0f);
b2ShapeDef groundShapeDef = box2d.b2DefaultShapeDef();
groundShapeDef.material.friction = 1.0f;

box2d.b2CreatePolygonShape(ground1, &groundShapeDef, &groundBox);
box2d.b2CreatePolygonShape(ground2, &groundShapeDef, &groundBox);


b2BodyDef ballDef = box2d.b2DefaultBodyDef();
ballDef.type = b2BodyType_b2_dynamicBody;
ballDef.position.x = 4.0f;
ballDef.position.y = 20.0f;

b2BodyId[12] balls = [];
b2Circle circle;
circle.center.x = 0.0f;
circle.center.y = 0.0f;
circle.radius = 0.5f;

b2ShapeDef ballShapeDef = box2d.b2DefaultShapeDef();
ballShapeDef.density = 1.0f;
ballShapeDef.material.friction = 0.5f;
ballShapeDef.material.restitution = 0.9f;


for (i in 0 ..< NR_BALLS) {
	b2BodyId tmp = box2d.b2CreateBody(world, ballDef);
	balls[i] = *tmp;
	box2d.b2CreateCircleShape(balls[i], ballShapeDef, circle);
	ballDef.position.x = ballDef.position.x + 2.0f;
}

f32 timeStep = 1.0f / 60.0f;
int subSteps = 4;

while (StatusRunning)
{
	while (sdl3.SDL_PollEvent(&event[SDL3_EVENT_TYPE_OFFSET])) {
		if (*eventType == g.SDL_EVENT_QUIT) {
			StatusRunning = false;
		}
		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE) {
				StatusRunning = false;
			}
		}
	}

	sdl3.SDL_RenderTexture(renderer, tenniscourtTexture, null, null);

	for (i in 0 ..< NR_BALLS) {
		b2Vec2 position = box2d.b2Body_GetPosition(balls[i]);
		b2Rot rotation = box2d.b2Body_GetRotation(balls[i]);
		float angle = box2d.b2Atan2(rotation.s, rotation.c);
		float angleDegrees = -angle * (180.0 / B2_PI);

		destRect[0] = position.x * PIXELS_PER_METER;
		destRect[1] = (SCREEN_HEIGHT - (position.y * PIXELS_PER_METER));
		destRect[2] = 32;
		destRect[3] = 32;

		sdl3.SDL_RenderTextureRotated(renderer, ballTexture, ballSrcRectVoetbal, destRect, angleDegrees, null, g.SDL_FLIP_NONE);
	}

	box2d.b2World_Step(world, timeStep, subSteps);
	sdl3.SDL_RenderPresent(renderer);
}

box2d.b2DestroyWorld(world);

sdl3.SDL_DestroyTexture(tenniscourtTexture);
sdl3.SDL_DestroyTexture(ballTexture);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
