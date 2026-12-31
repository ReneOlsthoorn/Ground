
// Pinball machine using the Box2D physics engine. Works on Windows and Linux
//
// Left Shift    : left flipper    (cursor left also works)
// Right Shift   : right flipper   (cursor right also works)
// Space         : hold to pull the plunger, release to launch the ball. Starts a new game after game over.
//                 During the game: bump the machine, so the ball shoots up.
// Escape        : quit
//
// All positions in this file are pixels of the background image pinball_machine960y.png, with y going down.
// Box2D works with meters and y going up. The functions toWorldX and toWorldY do the conversion.

#template raylib

#define SCREEN_WIDTH 542
#define SCREEN_HEIGHT 960
#define SCREEN_HEIGHT_F 960.0
#library raylib raylib.dll raylib
#library box2d libbox2d.dll box2d

#define PIXELS_PER_METER 32.0
#define STEPS_PER_FRAME 4
#define STEPS_PER_SECOND 240.0
#define BALLS_PER_GAME 3
#define BALL_RADIUS 12.0
#define BALL_START_X 510.0
#define BALL_START_Y 799.0
#define LANE_LEFT 491.0
#define DRAIN_Y 818.0
#define MAX_BONUS 4
#define SAVE_SECONDS 12
#define BUMP_SPEED 18.0
#define BUMP_WAIT_FRAMES 60

// The two flippers. The right one is the mirror image of the left one.
#define FLIPPER_Y 719.0
#define FLIPPER_LEFT_X 165.0
#define FLIPPER_RIGHT_X 327.0
#define FLIPPER_LENGTH 68.8
#define FLIPPER_REST 0.568
#define FLIPPER_UP 0.52
#define FLIPPER_SPEED 22.0
#define FLIPPER_POINTS 24

#define KEY_SPACE 32
#define KEY_LEFT_SHIFT 340
#define KEY_RIGHT_SHIFT 344
#define RL_QUADS 7
#define COLOR_DIM 0xa0301008
#define COLOR_FLASH 0x90ffffff
#define COLOR_YELLOW 0xff40d8ff


raylib.SetConfigFlags(CONFIG_FLAG_MSAA_4X_HINT);
raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Pinball machine Box2D");
raylib.SetTargetFPS(60);
raylib.InitAudioDevice();


// ---------------------------------------------------------------------------------------------
// Images. The flippers and the ball are painted in the background. They are cut out of it, so
// they can move, and the holes that they leave are filled up.
// ---------------------------------------------------------------------------------------------

raylib_Texture2D machineTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/pinball_machine960y.png");
raylib_Image tableImage = raylib.LoadImage(GC_CurrentExeDir + "/image/pinball_machine960y.png");
if (machineTexture.id == 0 or tableImage.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8) {
	raylib.CloseAudioDevice();
	raylib.CloseWindow();
	return;
}
byte* tablePixels = tableImage.data;
int tableLineSize = tableImage.width * 3;

function copyPixel(int fromX, int fromY, int toX, int toY) {
	int from = (fromY * tableLineSize) + (fromX * 3);
	int to = (toY * tableLineSize) + (toX * 3);
	for (c in 0..2)
		tablePixels[to + c] = tablePixels[from + c];
}

// The distance between a point and a line piece. Sets segmentPart: 0.0 is near a, 1.0 is near b.
float segmentPart = 0.0;
function distanceToSegment(float px, float py, float ax, float ay, float bx, float by) : float {
	float dx = bx - ax;
	float dy = by - ay;
	segmentPart = (((px - ax) * dx) + ((py - ay) * dy)) / ((dx * dx) + (dy * dy));
	if (segmentPart < 0.0) segmentPart = 0.0;
	if (segmentPart > 1.0) segmentPart = 1.0;
	float nearX = px - (ax + (dx * segmentPart));
	float nearY = py - (ay + (dy * segmentPart));
	return gc.sqrt((nearX * nearX) + (nearY * nearY));
}

function distance(float ax, float ay, float bx, float by) : float {
	float dx = ax - bx;
	float dy = ay - by;
	return gc.sqrt((dx * dx) + (dy * dy));
}

// Fill a pixel that is covered by the left flipper. The right flipper uses the same pixels, mirrored.
function fillFlipperPixel(int x, int y, int toX) {
	float ring = distance(x, y, 246.5, 803.0);
	float darkEdge = 156.0 + ((y - 640) * 0.5);
	float lightEdge = 200.0 + ((y - 660) * 0.325);
	if (ring < 65.0) {
		copyPixel(238, gc.min(gc.max(y, 744), 758), toX, y);      // the red circle
	} else if (ring < 67.0) {
		copyPixel(70, 850, toX, y);                               // the black line around it
	} else if (x > lightEdge) {
		copyPixel(232, gc.min(y, 730), toX, y);                   // the light beam
	} else if (x > darkEdge) {
		copyPixel(212, gc.min(y, 730), toX, y);                   // the edge of the beam
	} else if (y < 750) {
		copyPixel(17, y, toX, y);                                 // the blue table
	} else {
		copyPixel(178, y, toX, y);
	}
}

for (y in 695..775) {
	for (x in 140..240) {
		float holeDistance = distanceToSegment(x, y, FLIPPER_LEFT_X, FLIPPER_Y, 223.0, 756.0);
		if (holeDistance < 20.0 - (segmentPart * 9.0)) {
			fillFlipperPixel(x, y, x);
			fillFlipperPixel(x, y, 492 - x);
		}
	}
}
for (y in 778..811)
	for (x in 493..526)
		copyPixel(x, y - 40, x, y);

raylib_Texture2D tableTexture = raylib.LoadTextureFromImage(tableImage);
raylib.UnloadImage(tableImage);
raylib.SetTextureFilter(machineTexture, TEXTURE_FILTER_BILINEAR);
raylib.SetTextureWrap(machineTexture, TEXTURE_WRAP_CLAMP);


// ---------------------------------------------------------------------------------------------
// Sounds
// ---------------------------------------------------------------------------------------------

raylib_Wave wave1 = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hit.wav");
raylib_Sound soundBumper = raylib.LoadSoundFromWave(wave1);
raylib.UnloadWave(wave1);
raylib_Wave wave2 = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hit2.wav");
raylib_Sound soundSling = raylib.LoadSoundFromWave(wave2);
raylib.UnloadWave(wave2);
raylib_Wave wave3 = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/coin.wav");
raylib_Sound soundTarget = raylib.LoadSoundFromWave(wave3);
raylib.UnloadWave(wave3);
raylib_Wave wave4 = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/powerup.wav");
raylib_Sound soundBonus = raylib.LoadSoundFromWave(wave4);
raylib.UnloadWave(wave4);
raylib_Wave wave5 = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/fall.wav");
raylib_Sound soundDrain = raylib.LoadSoundFromWave(wave5);
raylib.UnloadWave(wave5);
raylib_Wave wave6 = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/select.wav");
raylib_Sound soundFlipper = raylib.LoadSoundFromWave(wave6);
raylib.UnloadWave(wave6);
raylib_Wave wave7 = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/jump.wav");
raylib_Sound soundLaunch = raylib.LoadSoundFromWave(wave7);
raylib.UnloadWave(wave7);
raylib.SetSoundVolume(soundFlipper, 0.4f);


// ---------------------------------------------------------------------------------------------
// The walls of the table, as x,y pairs that follow the drawing.
// ---------------------------------------------------------------------------------------------

function toWorldX(float x) : float { return x / PIXELS_PER_METER; }
function toWorldY(float y) : float { return (SCREEN_HEIGHT_F - y) / PIXELS_PER_METER; }

b2WorldDef worldDef = box2d.b2DefaultWorldDef();
worldDef.gravity.x = 0.0f;
worldDef.gravity.y = -17.0f;
worldDef.maximumLinearSpeed = 45.0f;
b2WorldId world = box2d.b2CreateWorld(worldDef);

b2BodyDef tableDef = box2d.b2DefaultBodyDef();
b2BodyId table = box2d.b2CreateBody(world, tableDef);
b2BodyId gate = box2d.b2CreateBody(world, tableDef);      // can be opened and closed

b2ShapeDef wallDef = box2d.b2DefaultShapeDef();
wallDef.material.friction = 0.1f;
wallDef.material.restitution = 0.5f;

b2Segment wallSegment;
function addWall(int* points, int count) {
	for (i in 0 ..< count - 1) {
		wallSegment.point1.x = toWorldX(points[i * 2]);
		wallSegment.point1.y = toWorldY(points[(i * 2) + 1]);
		wallSegment.point2.x = toWorldX(points[(i * 2) + 2]);
		wallSegment.point2.y = toWorldY(points[(i * 2) + 3]);
		box2d.b2CreateSegmentShape(table, &wallDef, &wallSegment);
	}
}

b2Capsule postCapsule;
function addPost(b2BodyId body, float x1, float y1, float x2, float y2, float radius) {
	postCapsule.center1.x = toWorldX(x1);
	postCapsule.center1.y = toWorldY(y1);
	postCapsule.center2.x = toWorldX(x2);
	postCapsule.center2.y = toWorldY(y2);
	postCapsule.radius = radius / PIXELS_PER_METER;
	box2d.b2CreateCapsuleShape(body, &wallDef, &postCapsule);
}

b2Circle bumperCircle;
function addBumper(float x, float y, float radius) {
	bumperCircle.center.x = toWorldX(x);
	bumperCircle.center.y = toWorldY(y);
	bumperCircle.radius = radius / PIXELS_PER_METER;
	box2d.b2CreateCircleShape(table, &wallDef, &bumperCircle);
}

// The left side: outer wall, the pointed bumper and the bottom, which ends in the middle of the red circle.
int[] leftWall = [14,214, 14,330, 20,362, 29,390, 41,420, 57,447, 67,462, 70,472, 66,484, 40,511, 25,532, 14,554, 14,745, 50,758, 185,830, 246,856] asm;
// The right side: the same bottom, up to the kicker plate, around the black arc and back down the launch lane.
int[] rightWall = [246,856, 307,830, 442,758, 479,745, 479,488, 461,464, 461,461, 432,431, 425,428, 417,415, 413,403, 414,388, 430,350, 441,322,
	447,300, 447,270, 440,240, 425,212, 405,191, 380,171, 362,161, 355,149, 356,136, 364,127, 376,124, 390,128, 412,141, 432,157, 455,184, 474,216,
	486,250, 491,285, 491,812, 528,812, 528,214] asm;
// The black arc at the left.
int[] leftArc = [178,124, 164,127, 140,142, 115,163, 95,189, 79,220, 69,254, 66,285, 67,320, 73,350, 85,383, 101,412, 119,432, 128,436, 134,430,
	132,416, 119,389, 107,355, 101,320, 101,290, 105,262, 114,235, 131,205, 152,182, 176,164, 192,156, 199,145, 197,133, 189,126, 178,124] asm;
// The metal strips under the slingshots, that lead the ball to the flippers. The first line ends just above the
// round end of the flipper, so a slow ball does not stop in front of it.
int[] leftGuide = [51,638, 57,648, 66,655, 151,696, 163,703, 152,703, 145,709, 142,721, 135,720, 56,681, 48,668, 48,642, 51,638] asm;
int[] rightGuide = [441,638, 435,648, 426,655, 341,696, 329,703, 340,703, 347,709, 350,721, 357,720, 436,681, 444,668, 444,642, 441,638] asm;

addWall(&leftWall[0], countof(leftWall) / 2);
addWall(&rightWall[0], countof(rightWall) / 2);
addWall(&leftArc[0], countof(leftArc) / 2);
addWall(&leftGuide[0], countof(leftGuide) / 2);
addWall(&rightGuide[0], countof(rightGuide) / 2);

// The big arch at the top is a part of a circle, with center 271,325 and a radius of 280 pixels.
int[82] arch = [] asm;
for (i in 0..40) {
	f32 archAngle = 0.4076 + (i * 0.058165);
	b2CosSin archCs = box2d.b2ComputeCosSin(archAngle);
	arch[i * 2] = 271.0 + (280.0 * archCs.cosine);
	arch[(i * 2) + 1] = 325.0 - (280.0 * archCs.sine);
}
addWall(&arch[0], 41);

// The gate at the top right lets the ball out of the launch lane, but not back in.
addPost(gate, 485.0, 132.0, 437.0, 175.0, 8.0);

// Everything with a white rubber around it bounces more.
wallDef.material.restitution = 0.6f;
addPost(table, 248.0, 117.0, 248.0, 162.0, 9.0);      // between the lanes 1, 2 and 3
addPost(table, 305.0, 117.0, 305.0, 162.0, 9.0);
addPost(table, 160.0, 346.0, 182.0, 388.0, 13.0);
addPost(table, 377.0, 346.0, 355.0, 388.0, 13.0);
addPost(table, 204.0, 454.0, 248.0, 435.0, 14.0);     // the diamond
addPost(table, 248.0, 435.0, 292.0, 454.0, 14.0);
addPost(table, 292.0, 454.0, 248.0, 473.0, 14.0);
addPost(table, 248.0, 473.0, 204.0, 454.0, 14.0);
addPost(table, 102.0, 548.0, 102.0, 608.0, 16.0);     // left slingshot
addPost(table, 102.0, 608.0, 142.0, 630.0, 16.0);
addPost(table, 142.0, 630.0, 102.0, 548.0, 16.0);
addPost(table, 390.0, 548.0, 390.0, 608.0, 16.0);     // right slingshot
addPost(table, 390.0, 608.0, 350.0, 630.0, 16.0);
addPost(table, 350.0, 630.0, 390.0, 548.0, 16.0);
addPost(table, 425.0, 234.0, 437.0, 262.0, 4.0);      // the 5000 target
addPost(table, 437.0, 262.0, 439.0, 290.0, 4.0);
addPost(table, 439.0, 290.0, 433.0, 326.0, 4.0);

float[] bumperX = [218.0, 331.0, 274.5] asm;
float[] bumperY = [235.5, 235.5, 333.0] asm;
int[] bumperPoints = [25, 100, 50] asm;
int[3] bumperFlash = [] asm;
#define BUMPER_RADIUS 36.0
for (i in 0..2)
	addBumper(bumperX[i], bumperY[i], BUMPER_RADIUS);


// ---------------------------------------------------------------------------------------------
// The flippers. A kinematic body goes exactly where we want and can not be pushed away by the ball.
// ---------------------------------------------------------------------------------------------

b2Vec2[6] flipperPoints = [];
function setFlipperPoint(int nr, float x, float y) {
	flipperPoints[nr].x = x / PIXELS_PER_METER;
	flipperPoints[nr].y = y / PIXELS_PER_METER;
}

b2ShapeDef flipperShapeDef = box2d.b2DefaultShapeDef();
flipperShapeDef.material.friction = 0.3f;
flipperShapeDef.material.restitution = 0.2f;

b2BodyDef flipperDef = box2d.b2DefaultBodyDef();
flipperDef.type = b2BodyType_b2_kinematicBody;
flipperDef.enableSleep = false;
flipperDef.position.y = toWorldY(FLIPPER_Y);

// The flipper is a small pointed shape with a border of 6 pixels around it. side is 1.0 for left and -1.0 for right.
function addFlipperShape(b2BodyId body, float side) {
	setFlipperPoint(0, side * FLIPPER_LENGTH, 0.0);
	setFlipperPoint(1, side * 1.2, 8.9);
	setFlipperPoint(2, side * -6.4, 6.4);
	setFlipperPoint(3, side * -9.0, 0.0);
	setFlipperPoint(4, side * -6.4, -6.4);
	setFlipperPoint(5, side * 1.2, -8.9);
	b2Hull hull = box2d.b2ComputeHull(&flipperPoints[0], 6);
	b2Polygon flipperPolygon = box2d.b2MakePolygon(&hull, 0.1875f);
	box2d.b2CreatePolygonShape(body, &flipperShapeDef, &flipperPolygon);
}

b2CosSin restCs = box2d.b2ComputeCosSin(FLIPPER_REST);
flipperDef.position.x = toWorldX(FLIPPER_LEFT_X);
flipperDef.rotation.c = restCs.cosine;
flipperDef.rotation.s = 0.0 - restCs.sine;
b2BodyId leftFlipper = box2d.b2CreateBody(world, flipperDef);
addFlipperShape(leftFlipper, 1.0);

flipperDef.position.x = toWorldX(FLIPPER_RIGHT_X);
flipperDef.rotation.s = restCs.sine;
b2BodyId rightFlipper = box2d.b2CreateBody(world, flipperDef);
addFlipperShape(rightFlipper, -1.0);

bool leftPressed = false;
bool rightPressed = false;

function flipperAngle(b2BodyId body) : float {
	b2Rot rotation = box2d.b2Body_GetRotation(body);
	float angle = box2d.b2Atan2(rotation.s, rotation.c);
	return angle;
}

// Turn to the wanted angle with a limited speed. Never turns too far.
function moveFlipper(b2BodyId body, float wantedAngle) {
	float speed = (wantedAngle - flipperAngle(body)) * STEPS_PER_SECOND;
	if (speed > FLIPPER_SPEED) speed = FLIPPER_SPEED;
	if (speed < 0.0 - FLIPPER_SPEED) speed = 0.0 - FLIPPER_SPEED;
	box2d.b2Body_SetAngularVelocity(body, speed);
}


// ---------------------------------------------------------------------------------------------
// The ball
// ---------------------------------------------------------------------------------------------

b2BodyDef ballDef = box2d.b2DefaultBodyDef();
ballDef.type = b2BodyType_b2_dynamicBody;
ballDef.position.x = toWorldX(BALL_START_X);
ballDef.position.y = toWorldY(BALL_START_Y);
ballDef.isBullet = true;
ballDef.enableSleep = false;
b2BodyId ball = box2d.b2CreateBody(world, ballDef);

b2Circle ballCircle;
ballCircle.center.x = 0.0f;
ballCircle.center.y = 0.0f;
ballCircle.radius = BALL_RADIUS / PIXELS_PER_METER;
b2ShapeDef ballShapeDef = box2d.b2DefaultShapeDef();
ballShapeDef.density = 1.0f;
ballShapeDef.material.friction = 0.1f;
ballShapeDef.material.restitution = 0.2f;
box2d.b2CreateCircleShape(ball, ballShapeDef, ballCircle);

float ballX = BALL_START_X;      // the position in pixels
float ballY = BALL_START_Y;
float ballSpeed = 0.0;

b2Vec2 newVelocity;
function setBallVelocity(float x, float y) {
	newVelocity.x = x;
	newVelocity.y = y;
	box2d.b2Body_SetLinearVelocity(ball, newVelocity);
}

b2Vec2 newPosition;
b2Rot newRotation;
function putBallInLane() {
	newPosition.x = toWorldX(BALL_START_X);
	newPosition.y = toWorldY(BALL_START_Y);
	newRotation.c = 1.0f;
	newRotation.s = 0.0f;
	box2d.b2Body_SetTransform(ball, newPosition, newRotation);
	box2d.b2Body_SetAngularVelocity(ball, 0.0f);
	setBallVelocity(0.0, 0.0);
	box2d.b2Body_Disable(gate);
}

// Shoot the ball away from a point. y goes down, just like in the image.
function kickBallFrom(float x, float y, float speed) {
	float dx = ballX - x;
	float dy = ballY - y;
	float length = gc.sqrt((dx * dx) + (dy * dy));
	if (length > 0.1)
		setBallVelocity((dx / length) * speed, 0.0 - ((dy / length) * speed));
}


// ---------------------------------------------------------------------------------------------
// The rules of the game
// ---------------------------------------------------------------------------------------------

int score = 0;
int highscore = 0;
int ballNumber = 1;
int multiplier = 1;          // goes up when the lanes 1, 2 and 3 are all lit
int bonusLights = 0;         // the four triangles in the middle: 10.000 points each at the end of the ball
bool gameOver = false;
bool inPlay = false;         // the ball left the launch lane
bool extraBall = false;
bool extraBallGiven = false; // only one extra ball for each ball
bool specialLit = false;     // the 10X at the kicker plate
int saveFrames = 0;          // SHOOT AGAIN is lit: a lost ball is given back
int kickWait = 0;            // physics steps before the next kick can happen
int stuckSteps = 0;
int bumpWait = 0;            // frames before the machine can be bumped again
float plunger = 0.0;         // 0.0 is released, 1.0 is completely pulled
int frameCount = 0;
int messageFrames = 0;
string message = "";
int leftSlingFlash = 0;
int rightSlingFlash = 0;
int plateFlash = 0;

int[3] laneLit = [] asm;
int[7] arrowLit = [] asm;
int[3] targetLit = [1, 1, 1] asm;      // 2000, 3000 and 5000
int[] targetPoints = [2000, 3000, 5000] asm;
int[4] slotInside = [] asm;            // prevents counting the same visit twice
int[4] slotX = [31, 68, 424, 460] asm;
int[4] slotTop = [612, 555, 555, 612] asm;
bool orbitInside = false;

function showMessage(string text) {
	message = text;
	messageFrames = 120;
}

function addScore(int points) {
	score = score + (points * multiplier);
}

function resetLights() {
	for (i in 0..2) {
		laneLit[i] = 0;
		targetLit[i] = 1;
	}
	for (i in 0..6)
		arrowLit[i] = 0;
	bonusLights = 0;
	multiplier = 1;
	specialLit = false;
	extraBall = false;
	extraBallGiven = false;
}

function startBall() {
	inPlay = false;
	saveFrames = 0;
	plunger = 0.0;
	stuckSteps = 0;
	putBallInLane();
}

function startGame() {
	score = 0;
	ballNumber = 1;
	gameOver = false;
	resetLights();
	startBall();
}

function ballLost() {
	raylib.PlaySound(soundDrain);
	if (saveFrames > 0 or extraBall) {
		if (saveFrames == 0)
			extraBall = false;
		showMessage("SHOOT AGAIN");
		startBall();
		return;
	}
	int bonus = bonusLights * 10000;
	if (bonus > 0)
		showMessage("BONUS " + bonus * multiplier);
	addScore(bonus);
	resetLights();
	if (score > highscore)
		highscore = score;
	ballNumber++;
	startBall();
	if (ballNumber > BALLS_PER_GAME) {
		ballNumber = BALLS_PER_GAME;
		gameOver = true;
	}
}

function hitTarget(int nr) {
	kickWait = 40;
	raylib.PlaySound(soundTarget);
	if (targetLit[nr] == 0) {
		addScore(100);
		return;
	}
	targetLit[nr] = 0;
	addScore(targetPoints[nr]);
	if (targetLit[0] + targetLit[1] + targetLit[2] == 0) {
		specialLit = true;
		showMessage("SPECIAL IS LIT");
	}
}

function advanceBonus() {
	raylib.PlaySound(soundTarget);
	addScore(500);
	if (bonusLights < MAX_BONUS)
		bonusLights++;
}

function checkBumpers() {
	for (i in 0..2) {
		if (distance(ballX, ballY, bumperX[i], bumperY[i]) < BUMPER_RADIUS + BALL_RADIUS + 1.5) {
			kickBallFrom(bumperX[i], bumperY[i], 15.0);
			bumperFlash[i] = 8;
			kickWait = 12;
			addScore(bumperPoints[i]);
			raylib.PlaySound(soundBumper);
		}
	}
}

function checkKickers() {
	// The long sides of the slingshots
	if (distanceToSegment(ballX, ballY, 102.0, 548.0, 142.0, 630.0) < 16.0 + BALL_RADIUS + 1.5 and ballX > 116.0 and segmentPart > 0.05 and segmentPart < 0.95) {
		setBallVelocity(8.0, 9.0);
		leftSlingFlash = 8;
		kickWait = 24;
		addScore(10);
		raylib.PlaySound(soundSling);
	}
	if (distanceToSegment(ballX, ballY, 390.0, 548.0, 350.0, 630.0) < 16.0 + BALL_RADIUS + 1.5 and ballX < 376.0 and segmentPart > 0.05 and segmentPart < 0.95) {
		setBallVelocity(-8.0, 9.0);
		rightSlingFlash = 8;
		kickWait = 24;
		addScore(10);
		raylib.PlaySound(soundSling);
	}
	// The metal plate that the SPECIAL arrow points at
	if (distanceToSegment(ballX, ballY, 432.0, 431.0, 461.0, 461.0) < BALL_RADIUS + 1.5) {
		setBallVelocity(-11.0, -7.0);
		plateFlash = 8;
		kickWait = 40;
		if (specialLit) {
			specialLit = false;
			for (i in 0..2)
				targetLit[i] = 1;
			addScore(10000);
			showMessage("SPECIAL 10X");
			raylib.PlaySound(soundBonus);
		} else {
			addScore(1000);
			raylib.PlaySound(soundTarget);
		}
	}
	// The closed gate throws the ball back over the arc
	if (inPlay and distanceToSegment(ballX, ballY, 485.0, 132.0, 437.0, 175.0) < 8.0 + BALL_RADIUS + 1.5) {
		setBallVelocity(-12.0, 9.0);
		kickWait = 24;
		raylib.PlaySound(soundSling);
	}
}

function checkTargets() {
	if (distanceToSegment(ballX, ballY, 125.0, 215.0, 109.0, 248.0) < BALL_RADIUS + 3.0)
		hitTarget(0);
	else if (distanceToSegment(ballX, ballY, 102.0, 274.0, 101.0, 308.0) < BALL_RADIUS + 3.0)
		hitTarget(1);
	else if (distanceToSegment(ballX, ballY, 437.0, 262.0, 439.0, 290.0) < 4.0 + BALL_RADIUS + 1.5)
		hitTarget(2);
	else if (distanceToSegment(ballX, ballY, 425.0, 234.0, 437.0, 262.0) < 4.0 + BALL_RADIUS + 1.5)
		hitTarget(2);
	else if (distanceToSegment(ballX, ballY, 439.0, 290.0, 433.0, 326.0) < 4.0 + BALL_RADIUS + 1.5)
		hitTarget(2);
}

function checkLanes() {
	// Lanes 1, 2 and 3 at the top
	if (ballY > 125.0 and ballY < 155.0) {
		for (i in 0..2) {
			int laneX = 220 + (i * 57);
			if (ballX > laneX - 16 and ballX < laneX + 16 and laneLit[i] == 0) {
				laneLit[i] = 1;
				addScore(1000);
				raylib.PlaySound(soundTarget);
			}
		}
		if (laneLit[0] + laneLit[1] + laneLit[2] == 3) {
			for (i in 0..2)
				laneLit[i] = 0;
			if (multiplier < 5)
				multiplier++;
			showMessage("ALL POINTS X " + multiplier);
			raylib.PlaySound(soundBonus);
		}
	}

	// The slots at the left and right side: 0 and 3 are the outer lanes, 1 and 2 lead to the flippers.
	for (i in 0..3) {
		bool inside = ballX > slotX[i] - 18 and ballX < slotX[i] + 18 and ballY > slotTop[i] and ballY < slotTop[i] + 56;
		if (inside and slotInside[i] == 0) {
			if ((i == 0 or i == 3) and bonusLights == MAX_BONUS and !extraBallGiven) {
				extraBall = true;
				extraBallGiven = true;
				showMessage("EXTRA BALL");
				raylib.PlaySound(soundBonus);
			}
			advanceBonus();
		}
		slotInside[i] = 0;
		if (inside)
			slotInside[i] = 1;
	}
}

// The seven arrows in the left orbit light up one by one. All lit? Then the 2000 below them is worth its points.
int[] arrows = [127,101,147,123,121,127,  89,129,110,151,83,156,  54,167,81,180,58,193,  35,209,64,219,43,235,  22,261,52,261,37,283,
	23,311,52,305,42,330,  33,360,61,349,55,375] asm;
int arrowsLit = 0;

function checkOrbit() {
	arrowsLit = 0;
	for (i in 0..6) {
		float arrowX = (arrows[i * 6] + arrows[(i * 6) + 2] + arrows[(i * 6) + 4]) / 3.0;
		float arrowY = (arrows[(i * 6) + 1] + arrows[(i * 6) + 3] + arrows[(i * 6) + 5]) / 3.0;
		if (distance(ballX, ballY, arrowX, arrowY) < 28.0 and arrowLit[i] == 0) {
			arrowLit[i] = 1;
			addScore(100);
		}
		arrowsLit = arrowsLit + arrowLit[i];
	}
	bool onCircle = distance(ballX, ballY, 117.0, 472.0) < 24.0;
	if (onCircle and !orbitInside and arrowsLit == 7) {
		for (i in 0..6)
			arrowLit[i] = 0;
		addScore(2000);
		advanceBonus();
	}
	orbitInside = onCircle;
}

function stepPhysics() {
	float leftWanted = 0.0 - FLIPPER_REST;
	float rightWanted = FLIPPER_REST;
	if (leftPressed) leftWanted = FLIPPER_UP;
	if (rightPressed) rightWanted = 0.0 - FLIPPER_UP;
	moveFlipper(leftFlipper, leftWanted);
	moveFlipper(rightFlipper, rightWanted);

	box2d.b2World_Step(world, 0.00416667f, 4);

	b2Vec2 position = box2d.b2Body_GetPosition(ball);
	b2Vec2 velocity = box2d.b2Body_GetLinearVelocity(ball);
	ballX = position.x * PIXELS_PER_METER;
	ballY = SCREEN_HEIGHT_F - (position.y * PIXELS_PER_METER);
	ballSpeed = gc.sqrt((velocity.x * velocity.x) + (velocity.y * velocity.y));

	if (!inPlay) {
		if (ballX < 425.0 and ballY < 300.0) {
			inPlay = true;
			saveFrames = SAVE_SECONDS * 60;
			box2d.b2Body_Enable(gate);
		}
		return;
	}

	if (kickWait > 0) {
		kickWait--;
	} else {
		checkBumpers();
		checkKickers();
		if (kickWait == 0)
			checkTargets();
	}
	checkLanes();
	checkOrbit();

	// A ball that lies still gets a push, but not when it is held by a flipper.
	if (ballSpeed < 0.3 and !leftPressed and !rightPressed) {
		stuckSteps++;
		if (stuckSteps > 480) {
			stuckSteps = 0;
			setBallVelocity(raylib.GetRandomValue(0, 10) - 5.0, 8.0);
		}
	} else {
		stuckSteps = 0;
	}

	if (ballY > DRAIN_Y or ballY < 0.0 or ballX < 0.0 or ballX > LANE_LEFT)
		ballLost();
}


// ---------------------------------------------------------------------------------------------
// Drawing
// ---------------------------------------------------------------------------------------------

raylib_Vector2 drawPoint = raylib_Vector2(0.0f, 0.0f);
function drawCircle(float x, float y, float radius, u32 color) {
	drawPoint.x = x;
	drawPoint.y = y;
	raylib.DrawCircleV(drawPoint, radius, color);
}

raylib_Vector2 corner1 = raylib_Vector2(0.0f, 0.0f);
raylib_Vector2 corner2 = raylib_Vector2(0.0f, 0.0f);
raylib_Vector2 corner3 = raylib_Vector2(0.0f, 0.0f);
function drawTriangle(int* points, u32 color) {      // raylib wants the corners counter-clockwise
	corner1.x = points[0];
	corner1.y = points[1];
	corner2.x = points[4];
	corner2.y = points[5];
	corner3.x = points[2];
	corner3.y = points[3];
	raylib.DrawTriangle(corner1, corner2, corner3, color);
}

function texturePoint(float textureX, float textureY, float x, float y) {
	raylib.rlTexCoord2f(textureX / SCREEN_WIDTH, textureY / SCREEN_HEIGHT);
	raylib.rlVertex2f(x, y);
}

// Draw a part of the original image, given as four corners (counter-clockwise), at its own place.
function drawImagePart(int* points) {
	raylib.rlSetTexture(machineTexture.id);
	raylib.rlBegin(RL_QUADS);
	raylib.rlColor4ub(255, 255, 255, 255);
	for (i in 0..3)
		texturePoint(points[i * 2], points[(i * 2) + 1], points[i * 2], points[(i * 2) + 1]);
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}

// The outline of the left flipper, relative to its turning point, when it points to the right.
float[24] outlineX = [] asm;
float[24] outlineY = [] asm;
for (i in 0 ..< FLIPPER_POINTS) {
	f32 outlineAngle = -1.4399 + ((i % 12) * 0.2618);      // half a circle around the tip...
	float outlineCenter = FLIPPER_LENGTH;
	float outlineRadius = 6.0;
	if (i >= 12) {                                         // ...and half a circle around the turning point
		outlineAngle = outlineAngle + 3.0107;
		outlineCenter = 0.0;
		outlineRadius = 15.0;
	}
	if (outlineAngle > 3.14159) outlineAngle = outlineAngle - 6.28318;
	b2CosSin outlineCs = box2d.b2ComputeCosSin(outlineAngle);
	outlineX[i] = outlineCenter + (outlineRadius * outlineCs.cosine);
	outlineY[i] = outlineRadius * outlineCs.sine;
}

float restCos = restCs.cosine;
float restSin = restCs.sine;

// side is 1.0 for left and -1.0 for right. angle is the current angle, where 0.0 is horizontal and up is positive.
function flipperPoint(float pivotX, float side, float x, float y, float angleCos, float angleSin) {
	float textureX = pivotX + (side * ((x * restCos) + (y * restSin)));
	float textureY = FLIPPER_Y + (x * restSin) - (y * restCos);
	float screenX = pivotX + (side * ((x * angleCos) - (y * angleSin)));
	float screenY = FLIPPER_Y - (x * angleSin) - (y * angleCos);
	texturePoint(textureX, textureY, screenX, screenY);
}

function drawFlipper(b2BodyId body, float pivotX, float side) {
	b2Rot rotation = box2d.b2Body_GetRotation(body);
	float angleCos = rotation.c;
	float angleSin = rotation.s * side;
	raylib.rlSetTexture(machineTexture.id);
	raylib.rlBegin(RL_QUADS);
	raylib.rlColor4ub(255, 255, 255, 255);
	for (i in 0 ..< FLIPPER_POINTS) {
		int first = i;
		int second = (i + 1) % FLIPPER_POINTS;
		if (side < 0.0) {               // mirrored, so go round the other way
			first = second;
			second = i;
		}
		flipperPoint(pivotX, side, 20.0, 0.0, angleCos, angleSin);
		flipperPoint(pivotX, side, outlineX[first], outlineY[first], angleCos, angleSin);
		flipperPoint(pivotX, side, outlineX[second], outlineY[second], angleCos, angleSin);
		flipperPoint(pivotX, side, outlineX[second], outlineY[second], angleCos, angleSin);
	}
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}

// The ball is a round piece of the original image: center 509.5,797 with a radius of 13.5 pixels.
function drawBall() {
	drawCircle(ballX + 2.0, ballY + 3.0, BALL_RADIUS, 0x50000000);
	raylib.rlSetTexture(machineTexture.id);
	raylib.rlBegin(RL_QUADS);
	raylib.rlColor4ub(255, 255, 255, 255);
	for (i in 0..23) {
		b2CosSin cs1 = box2d.b2ComputeCosSin((i * 0.261799) - 3.14159);
		b2CosSin cs2 = box2d.b2ComputeCosSin((((i + 1) % 24) * 0.261799) - 3.14159);
		texturePoint(509.5, 797.0, ballX, ballY);
		texturePoint(509.5 + (13.5 * cs1.cosine), 797.0 - (13.5 * cs1.sine), ballX + (BALL_RADIUS * cs1.cosine), ballY - (BALL_RADIUS * cs1.sine));
		texturePoint(509.5 + (13.5 * cs2.cosine), 797.0 - (13.5 * cs2.sine), ballX + (BALL_RADIUS * cs2.cosine), ballY - (BALL_RADIUS * cs2.sine));
		texturePoint(509.5 + (13.5 * cs2.cosine), 797.0 - (13.5 * cs2.sine), ballX + (BALL_RADIUS * cs2.cosine), ballY - (BALL_RADIUS * cs2.sine));
	}
	raylib.rlEnd();
	raylib.rlSetTexture(0);
}

int[] bonusTriangles = [246,642,265,671,227,671,  246,605,265,634,227,634,  246,569,265,597,227,597,  246,532,265,560,227,560] asm;
int[] slingFaces = [118,543,154,617,149,620,113,546,  374,543,379,546,343,620,338,617] asm;
int[] gateTop = [480,126,431,169,442,181,491,138] asm;
int[] gateSide = [477,290,477,308,528,308,528,290] asm;

// The lamps of the image look lit. A lamp that is off is made darker.
function drawLamps() {
	bool blink = ((frameCount / 15) % 2) == 0;

	for (i in 0..2) {
		if (laneLit[i] == 0)
			drawCircle(221.0 + (i * 56.3), 96.0, 11.5, COLOR_DIM);
	}
	for (i in 0..6) {
		if (arrowLit[i] == 0)
			drawTriangle(&arrows[i * 6], COLOR_DIM);
	}
	for (i in 0..3) {
		if (bonusLights <= i)
			drawTriangle(&bonusTriangles[i * 6], COLOR_DIM);
	}
	if (arrowsLit < 7) drawCircle(116.5, 471.5, 24.0, COLOR_DIM);
	if (targetLit[0] == 0) drawCircle(142.5, 247.5, 18.0, COLOR_DIM);
	if (targetLit[1] == 0) drawCircle(128.5, 298.0, 18.0, COLOR_DIM);
	if (targetLit[2] == 0) drawCircle(393.5, 282.5, 15.5, COLOR_DIM);
	if (!specialLit or !blink) {
		drawCircle(379.5, 509.0, 11.0, COLOR_DIM);
		drawCircle(349.5, 531.5, 10.5, COLOR_DIM);
	}
	if (bonusLights < MAX_BONUS or extraBallGiven or !blink) {      // the outer lanes give an extra ball when these are lit
		drawCircle(55.5, 725.0, 18.0, COLOR_DIM);
		drawCircle(437.5, 725.0, 18.0, COLOR_DIM);
	}
	bool saveLit = extraBall or (saveFrames > 0 and blink);
	if (!saveLit)
		drawCircle(246.5, 803.0, 24.0, COLOR_DIM);

	for (i in 0..2) {
		if (bumperFlash[i] > 0) {
			drawCircle(bumperX[i], bumperY[i], 37.0, COLOR_FLASH);
			bumperFlash[i] = bumperFlash[i] - 1;
		}
	}
	if (leftSlingFlash > 0) {
		leftSlingFlash--;
		drawTriangle(&slingFaces[0], COLOR_YELLOW);
	}
	if (rightSlingFlash > 0) {
		rightSlingFlash--;
		drawTriangle(&slingFaces[8], COLOR_YELLOW);
	}
	if (plateFlash > 0) {
		plateFlash--;
		drawCircle(454.0, 438.0, 14.0, COLOR_FLASH);
	}
}

function drawCenteredText(string text, int centerX, int y, int size, u32 color) {
	int width = raylib.MeasureText(text, size);
	int left = centerX - (width / 2);
	raylib.DrawRectangle(left - 10, y - 6, width + 20, size + 12, 0xc0301008);
	raylib.DrawText(text, left, y, size, color);
}

function drawTexts() {
	raylib.DrawText("SCORE", 24, 22, 10, COLOR_LIGHTGRAY);
	raylib.DrawText("" + score, 24, 35, 20, COLOR_YELLOW);
	if (multiplier > 1)
		raylib.DrawText("X " + multiplier, 24, 60, 20, COLOR_WHITE);
	raylib.DrawText("HIGH", 440, 22, 10, COLOR_LIGHTGRAY);
	raylib.DrawText("" + highscore, 440, 35, 20, COLOR_YELLOW);
	raylib.DrawText("BALL " + ballNumber, 460, 60, 20, COLOR_WHITE);

	if (messageFrames > 0) {
		messageFrames--;
		drawCenteredText(message, 246, 380, 30, COLOR_YELLOW);
	}
	if (gameOver) {
		drawCenteredText("GAME OVER", 246, 500, 40, COLOR_WHITE);
		drawCenteredText("PRESS SPACE", 246, 690, 20, COLOR_WHITE);
	} else if (!inPlay and ballSpeed < 0.5) {
		drawCenteredText("HOLD SPACE AND RELEASE TO LAUNCH", 246, 500, 20, COLOR_WHITE);
		drawCenteredText("LEFT SHIFT  -  FLIPPERS  -  RIGHT SHIFT", 246, 690, 16, COLOR_WHITE);
	}
}

function drawPlunger() {
	if (plunger > 0.0)
		raylib.DrawRectangle(499, 834, 14, plunger * 70.0, 0xb03030ff);
}


// ---------------------------------------------------------------------------------------------
// The main loop
// ---------------------------------------------------------------------------------------------

// Bump the machine: the ball shoots up and gets a small random push to the side.
function bumpMachine() {
	b2Vec2 velocity = box2d.b2Body_GetLinearVelocity(ball);
	float speedX = velocity.x;
	float speedY = velocity.y;
	if (speedY < 0.0) speedY = 0.0;
	speedX = speedX + (raylib.GetRandomValue(0, 40) / 10.0) - 2.0;
	setBallVelocity(speedX, speedY + BUMP_SPEED);
	bumpWait = BUMP_WAIT_FRAMES;
	raylib.PlaySound(soundSling);
}

function handleKeys() {
	bool leftBefore = leftPressed;
	bool rightBefore = rightPressed;
	leftPressed = raylib.IsKeyDown(KEY_LEFT_SHIFT) or raylib.IsKeyDown(KEY_LEFT);
	rightPressed = raylib.IsKeyDown(KEY_RIGHT_SHIFT) or raylib.IsKeyDown(KEY_RIGHT);
	if ((leftPressed and !leftBefore) or (rightPressed and !rightBefore))
		raylib.PlaySound(soundFlipper);

	if (gameOver) {
		if (raylib.IsKeyPressed(KEY_SPACE))
			startGame();
		return;
	}

	if (bumpWait > 0)
		bumpWait--;
	if (inPlay and bumpWait == 0 and raylib.IsKeyPressed(KEY_SPACE))
		bumpMachine();

	bool ballOnPlunger = !inPlay and ballY > 790.0 and ballSpeed < 0.5;
	if (ballOnPlunger and raylib.IsKeyDown(KEY_SPACE)) {
		plunger = plunger + 0.02;
		if (plunger > 1.0) plunger = 1.0;
	} else {
		if (ballOnPlunger and plunger > 0.0) {
			setBallVelocity(0.0, 14.0 + (plunger * 24.0));
			raylib.PlaySound(soundLaunch);
		}
		plunger = 0.0;
	}
}

startGame();

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	handleKeys();
	for (physicsStep in 1..STEPS_PER_FRAME)
		stepPhysics();
	if (saveFrames > 0)
		saveFrames--;

	raylib.BeginDrawing();
	raylib.DrawTexture(tableTexture, 0, 0, COLOR_WHITE);
	drawLamps();
	drawPlunger();
	drawBall();
	drawFlipper(leftFlipper, FLIPPER_LEFT_X, 1.0);
	drawFlipper(rightFlipper, FLIPPER_RIGHT_X, -1.0);
	drawImagePart(&gateTop[0]);        // the ball rolls under the two metal strips
	drawImagePart(&gateSide[0]);
	drawTexts();
	raylib.EndDrawing();
	frameCount++;
}

box2d.b2DestroyWorld(world);

raylib.UnloadSound(soundBumper);
raylib.UnloadSound(soundSling);
raylib.UnloadSound(soundTarget);
raylib.UnloadSound(soundBonus);
raylib.UnloadSound(soundDrain);
raylib.UnloadSound(soundFlipper);
raylib.UnloadSound(soundLaunch);
raylib.CloseAudioDevice();
raylib.UnloadTexture(machineTexture);
raylib.UnloadTexture(tableTexture);
raylib.CloseWindow();
