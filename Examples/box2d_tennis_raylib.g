#template raylib

#include graphics_defines960x560.g
#library raylib raylib.dll raylib
#library box2d libbox2d.dll box2d

#define NR_BALLS 12
#define PIXELS_PER_METER 32
#define BALL_SIZE 32
#define B2_PI 3.141592653

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Box2d physics engine usage");
raylib.SetTargetFPS(60);

raylib_Texture2D tenniscourtTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/playfield1024.png");
if (tenniscourtTexture.id == 0) { raylib.CloseWindow(); return; }

raylib_Texture2D ballTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/3balls_32.png");
if (ballTexture.id == 0) { raylib.CloseWindow(); return; }

// Raylib uses hard pixels and repeating textures by default. SDL3 smooths and clamps.
raylib.SetTextureFilter(tenniscourtTexture, TEXTURE_FILTER_BILINEAR);
raylib.SetTextureWrap(tenniscourtTexture, TEXTURE_WRAP_CLAMP);
raylib.SetTextureFilter(ballTexture, TEXTURE_FILTER_BILINEAR);
raylib.SetTextureWrap(ballTexture, TEXTURE_WRAP_CLAMP);

raylib_Rectangle courtSrcRect = raylib_Rectangle(0.0f, 0.0f, 1.0f, 1.0f);
courtSrcRect.width = tenniscourtTexture.width;
courtSrcRect.height = tenniscourtTexture.height;
raylib_Rectangle courtDestRect = raylib_Rectangle(0.0f, 0.0f, 960.0f, 560.0f);
raylib_Vector2 courtOrigin = raylib_Vector2(0.0f, 0.0f);

raylib_Rectangle ballSrcRectVoetbal = raylib_Rectangle(0.0f, 0.0f, 32.0f, 32.0f);
raylib_Rectangle destRect = raylib_Rectangle(0.0f, 0.0f, 32.0f, 32.0f);
raylib_Vector2 ballOrigin = raylib_Vector2(16.0f, 16.0f);   // rotate around the middle of the ball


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

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.BeginDrawing();
	raylib.DrawTexturePro(tenniscourtTexture, courtSrcRect, courtDestRect, courtOrigin, 0.0f, COLOR_WHITE);

	for (i in 0 ..< NR_BALLS) {
		b2Vec2 position = box2d.b2Body_GetPosition(balls[i]);
		b2Rot rotation = box2d.b2Body_GetRotation(balls[i]);
		float angle = box2d.b2Atan2(rotation.s, rotation.c);
		float angleDegrees = -angle * (180.0 / B2_PI);

		// Raylib places the origin (the middle of the ball) at x,y. SDL3 places the top-left corner there.
		destRect.x = position.x * PIXELS_PER_METER + (BALL_SIZE / 2);
		destRect.y = SCREEN_HEIGHT - (position.y * PIXELS_PER_METER) + (BALL_SIZE / 2);

		raylib.DrawTexturePro(ballTexture, ballSrcRectVoetbal, destRect, ballOrigin, angleDegrees, COLOR_WHITE);
	}

	box2d.b2World_Step(world, timeStep, subSteps);
	raylib.EndDrawing();
}

box2d.b2DestroyWorld(world);

raylib.UnloadTexture(tenniscourtTexture);
raylib.UnloadTexture(ballTexture);
raylib.CloseWindow();
