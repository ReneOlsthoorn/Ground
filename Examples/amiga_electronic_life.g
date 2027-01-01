
#template sdl3

#include graphics_defines1280x720.g

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt
#windows #library kernel32 kernel32.dll

#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library xmp libxmp.dll xmp
#library glm libcglm-0.dll cglm
#library box2d libbox2d.dll box2d
#define PIXELS_PER_METER 32


u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
bool StatusRunning = true;
int frameCount = 0;
byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
int screenpitch = SCREEN_LINESIZE;
int scrollTextNeedle = 0;
int waterEffectOffset = 0;
float smileyYRadians = 0.0;
float smileyXRadians = 0.0;
#define ANALYZER_NUM 23
int[ANALYZER_NUM] analyzerLevels = [ ] asm;	// 0 - 108

byte* scrollText = `Electronic life is back!        The previous version was created in 1990, that is 36 years ago!        That version was created on the Amiga computer. Developed with an Amiga 500.        \
The logo on the top is the unaltered original from the Amiga, so pressing left mousebutton will not do anything now.        \
The demo didn't use a physics engine back then.        Perhaps the 68000 CPU was strong enough to do the calculations, but there was no opensource community offering those kind of libraries.        \
Calculating physics is also not easy. In those times 3D was just taking off.        Transparency was also hard back then. Now it is easy in SDL3.        \
In this version, the textscreen drawing is pretty fast asm code. The CPU has no problem drawing the entire screen. But I did it the right way: only the used lines in the spectrum analyzer are drawn.        \
Notice that the top logo will evolve in time. The logo will be painted life, like in the original version. So stay tuned, because that will be added.                `;


int RandomSeed = 123123;
sdl3.SDL_srand(RandomSeed);
int loopStartTicks = 0;
int debugBestTicks = 0xffff;
int	ballToShootIndex = 0;


#windows ptr processHandle = kernel32.GetCurrentProcess();
#windows int oldPriorityClass = kernel32.GetPriorityClass(processHandle);
#windows kernel32.SetPriorityClass(processHandle, HIGH_PRIORITY_CLASS);
#windows ptr thread1Handle = kernel32.GetCurrentThread();
#windows int oldThread1Prio = kernel32.GetThreadPriority(thread1Handle);
#windows kernel32.SetThreadPriority(thread1Handle, g.THREAD_PRIORITY_TIME_CRITICAL);  // Realtime priority gives us the best chance for 60hz screenrefresh.

sdl3.SDL_Init(g.SDL_INIT_VIDEO + g.SDL_INIT_AUDIO);
ptr window = sdl3.SDL_CreateWindow("Electronic Life 2026", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, SCREEN_WIDTH, SCREEN_HEIGHT);
sdl3.SDL_SetTextureScaleMode(texture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_SetRenderVSync(renderer, 1);
sdl3.SDL_HideCursor();
sdl3.SDL_SetRenderDrawColor(renderer, 0xff, 0xff, 0xff, 0xff);
sdl3.SDL_SetRenderScale(renderer, 1.0, 1.0);


#include amiga_electronic_life_images.g

#define SCREENFONT256FILEPATH "image/charset_protracker_16x16.png"
#include screen.g

#include amiga_electronic_life_3d.g


/*   COPY THE BACKGROUND TO THE PIXEL TEXTURE   */
sdl3.SDL_LockTexture(texture, null, &pixels, &screenpitch);
g.[pixels_p] = pixels;
gc.copy(elBackground, g.[pixels_p], SCREEN_LINESIZE*SCREEN_HEIGHT);
sdl3.SDL_UnlockTexture(texture);


/*   SOUND RELATED   */
string soundFile = "sound/mod/bbc never look back.mod";
#include soundtracker_xmp.g
if (SoundtrackerInit(soundFile, 100) == false) {
	SimpleMessage("Cannot play " + soundFile);
	SoundtrackerFree();
	sdl3.SDL_Quit();
	return;
}
int nrChannels = gc.min(SoundtrackerNrChannels(), 4);		// there is room for 4 channels on the screen
int analyzerSongPos = -1;		// the last row that was added to the analyzer
int analyzerRowNr = -1;

string[] NoteMapping = [ "C-", "C#", "D-", "D#", "E-", "F-", "F#", "G-", "G#", "A-", "A#", "B-" ];
function GetNoteInfo(int note, int sample, int effect) : string {
	if (note == 0 and sample == 0 and effect == 0) {
		return "--- 0000"; //"        ";
	}
	string result;
	if (note != 0) {
		note = gc.max(note - 49, 0);		// libxmp: 49 = C-1
		int octaaf = note / 12;
		int noteWithin = note % 12;
		result = NoteMapping[noteWithin] + (octaaf+1) + " ";
	} else {
		result = "--- ";
	}
	if (sample != 0 or effect != 0) {
		string sampleHex = gc.hex$(sample,1);    // the result of gc.hex$ is temporary, so store it first
		string effectHex = gc.hex$(effect,3);
		result = result + sampleHex + effectHex;
		//result = result + gc.hex$(sample,1) + gc.hex$(effect,3);
	} else
		result = "0000";
	return result;
}

function PrintMusicInfo() {
	gc.fill(g.[screentext_p]+((SCREEN_TEXTROWS-10)*SCREEN_TEXTCOLUMNS), 10*SCREEN_TEXTCOLUMNS, ' ');
	int nrRows = SoundtrackerNrRows(soundtrackerPatternNr);

	g.[screen_cursor] = SCREEN_TEXTCOLUMNS*35;
	for (i in 0..8) {
		int thisRow = soundtrackerRowNr + i;
		if (thisRow < 0 or thisRow >= nrRows) {
			g.[screen_cursor] = g.[screen_cursor] + SCREEN_TEXTCOLUMNS;
			continue;
		}
		for (v in 0 ..< nrChannels) {
			int note = 0;
			int sample = 0;
			int effect = 0;
			XmpEvent* event = SoundtrackerGetEvent(soundtrackerPatternNr, thisRow, v);
			if (event != null) {
				note = *event.note;
				sample = *event.ins;
				effect = (*event.fxt * 256) + *event.fxp;
			}
			string noteResult = GetNoteInfo(note, sample, effect);

			if (v == 0)
				g.[screen_cursor] = g.[screen_cursor] + 4;
			if (v == 1)
				g.[screen_cursor] = g.[screen_cursor] + 1;
			if (v == 2)
				g.[screen_cursor] = g.[screen_cursor] + 38;
			if (v == 3)
				g.[screen_cursor] = g.[screen_cursor] + 1;

			print(noteResult);
		}
		print("\n");
	}
}

function AddAnalyzerLevelForNote(int note) {
	if (note < 49)		// libxmp: 0 = no note, 49 = C-1
		return;

	note = note - 49;
	int levelNr = (note * ((23 << 10) / 36)) >> 10;

	if (levelNr < 0 or levelNr > 22)
		return;

	analyzerLevels[levelNr] = analyzerLevels[levelNr] + 54;
	if (analyzerLevels[levelNr] > 108)
		analyzerLevels[levelNr] = 108;

	if (levelNr > 0) {
		analyzerLevels[levelNr-1] = analyzerLevels[levelNr-1] + 25;
		if (analyzerLevels[levelNr-1] > 108)
			analyzerLevels[levelNr-1] = 108;
	}
	if (levelNr < 22) {
		analyzerLevels[levelNr+1] = analyzerLevels[levelNr+1] + 25;
		if (analyzerLevels[levelNr+1] > 108)
			analyzerLevels[levelNr+1] = 108;
	}
}

// Adds the notes of the row you are hearing, one time for each row.
function UpdateAnalyzer() {
	if (soundtrackerSongPos == analyzerSongPos and soundtrackerRowNr == analyzerRowNr)
		return;
	analyzerSongPos = soundtrackerSongPos;
	analyzerRowNr = soundtrackerRowNr;

	for (v in 0 ..< nrChannels) {
		XmpEvent* event = SoundtrackerGetEvent(soundtrackerPatternNr, soundtrackerRowNr, v);
		if (event != null)
			AddAnalyzerLevelForNote(*event.note);
	}
}


/*   SET FONT COLORS FOR TEXTSCREEN   */
u32* screenColorPalette = g.ScreenColorPalette;
screenColorPalette[6] = 0xff3344ff;
gc.fill(g.[screentext_p], SCREEN_TEXTSIZE, ' ');
gc.fill(g.[screentext_old_p], SCREEN_TEXTSIZE, ' ');
gc.fill(g.[screencolor_p], SCREEN_TEXTSIZE, 0x00);
gc.rectfill(g.[screencolor_p]+4, 17, 45, SCREEN_TEXTCOLUMNS, 0x06);
gc.rectfill(g.[screencolor_p]+59, 17, 45, SCREEN_TEXTCOLUMNS, 0x06);


/*   BOX2D   */
// Box2D works in meters, the screen in pixels: 32 pixels is 1 meter.

// Box2D normally uses the highest restitution of the two shapes. This callback multiplies them, so that
// every line has its own bounciness. In: xmm0 = restitution A, xmm2 = restitution B. Out: xmm0.
asm procedures {
MultiplyRestitution:
  mulss	xmm0, xmm2
  ret
}

b2WorldDef worldDef = box2d.b2DefaultWorldDef();
worldDef.gravity.x = 0.0f;
worldDef.gravity.y = -300.0f / PIXELS_PER_METER;
worldDef.enableSleep = false;
worldDef.restitutionCallback = g.MultiplyRestitution;
b2WorldId world = box2d.b2CreateWorld(worldDef);

b2BodyDef staticDef = box2d.b2DefaultBodyDef();
b2BodyId staticBody = box2d.b2CreateBody(world, staticDef);
b2ShapeDef lineShapeDef = box2d.b2DefaultShapeDef();
b2Capsule lineCapsule;

// The coordinates and the radius are in pixels.
function AddStaticLine(f32 x1, f32 y1, f32 x2, f32 y2, f32 radius, f32 restitution) {
	lineCapsule.center1.x = x1 / PIXELS_PER_METER;
	lineCapsule.center1.y = y1 / PIXELS_PER_METER;
	lineCapsule.center2.x = x2 / PIXELS_PER_METER;
	lineCapsule.center2.y = y2 / PIXELS_PER_METER;
	lineCapsule.radius = radius / PIXELS_PER_METER;
	lineShapeDef.material.restitution = restitution;
	box2d.b2CreateCapsuleShape(staticBody, lineShapeDef, lineCapsule);
}

lineShapeDef.material.friction = 0.0f;
AddStaticLine(800.0f, 540.0f, 1400.0f, 600.0f, 4.0f, 0.09f);
AddStaticLine(600.0f, 570.0f, 600.0f, 290.0f, 16.0f, 0.9f);
AddStaticLine(600.0f, 400.0f, 1000.0f, 400.0f, 4.0f, 0.8f);
AddStaticLine(1200.0f, 300.0f, 1200.0f, 400.0f, 4.0f, 0.9f);
AddStaticLine(480.0f, 185.0f, 2000.0f, 185.0f, 4.0f, 0.7f);
AddStaticLine(470.0f, 480.0f, 470.0f, 175.0f, 16.0f, 0.9f);
AddStaticLine(600.0f, 500.0f, 480.0f, 620.0f, 4.0f, 0.9f);
lineShapeDef.material.friction = 0.9f;
AddStaticLine(300.0f, 570.0f, 600.0f, 570.0f, 4.0f, 0.2f);
AddStaticLine(-1000.0f, 185.0f, 480.0f, 185.0f, 4.0f, 0.2f);
AddStaticLine(300.0f, 570.0f, 300.0f, 1200.0f, 4.0f, 0.2f);


/*   ADD FONT BALLS TO THE BOX2D WORLD   */
#define NR_BALLS 70
b2BodyId[NR_BALLS] ballBodies = [];
byte[NR_BALLS] ballLetters = [];

b2Circle ballCircle;
ballCircle.center.x = 0.0f;
ballCircle.center.y = 0.0f;
ballCircle.radius = 16.0f / PIXELS_PER_METER;    // with 17 the letters touch each other at the wall and jam

b2ShapeDef ballShapeDef = box2d.b2DefaultShapeDef();
ballShapeDef.density = 1.0f / (B2_PI * ballCircle.radius * ballCircle.radius);   // the mass of a ball is 1
ballShapeDef.material.friction = 1.0f;
ballShapeDef.material.restitution = 1.0f;

// A disabled body doesn't move, doesn't collide and isn't drawn. A ball is enabled when it is shot.
b2BodyDef ballDef = box2d.b2DefaultBodyDef();
ballDef.type = b2BodyType_b2_dynamicBody;
ballDef.position.x = -84.0f / PIXELS_PER_METER;
ballDef.position.y = 450.0f / PIXELS_PER_METER;
ballDef.isEnabled = false;

for (b in 0 ..< NR_BALLS) {
	b2BodyId newBall = box2d.b2CreateBody(world, ballDef);
	ballBodies[b] = *newBall;
	box2d.b2CreateCircleShape(ballBodies[b], ballShapeDef, ballCircle);
	ballLetters[b] = 'a';
}
f32 timeStep = 1.0f / 60.0f;
int subSteps = 4;

function ShouldBallBeHidden(int ballIndex) : bool {
	if (!box2d.b2Body_IsEnabled(ballBodies[ballIndex]))
		return true;
	b2Vec2 ballPos = box2d.b2Body_GetPosition(ballBodies[ballIndex]);
	float ballX = ballPos.x * PIXELS_PER_METER;
	float ballY = ballPos.y * PIXELS_PER_METER;
	return (ballX < -20.0 or ballX > 1300.0 or ballY < -20.0 or ballY > 740.0);
}
function DisableAllBalls() {
	for (b in 0 ..< NR_BALLS)
		box2d.b2Body_Disable(ballBodies[b]);
}


/*   ADD BALLS FOR 3D OBJECT   */
b2Circle cubeCircle;
cubeCircle.center.x = 0.0f;
cubeCircle.center.y = 0.0f;
cubeCircle.radius = 16.0f / PIXELS_PER_METER;

b2BodyDef cubePointDef = box2d.b2DefaultBodyDef();
cubePointDef.type = b2BodyType_b2_kinematicBody;
cubePointDef.position.x = 150.0f / PIXELS_PER_METER;
cubePointDef.position.y = 350.0f / PIXELS_PER_METER;

for (b in 0..< CUBE_SIZE)
{
	b2BodyId newPoint = box2d.b2CreateBody(world, cubePointDef);
	cubePointBodies[b] = *newPoint;
	box2d.b2CreateCircleShape(cubePointBodies[b], ballShapeDef, cubeCircle);
}


function GetNewScrollLetter() : int {
	u8 c = scrollText[scrollTextNeedle];
	scrollTextNeedle++;
	if (scrollText[scrollTextNeedle] == 0)
		scrollTextNeedle = 0;
	return c;
}



/*   MAINLOOP   */
while (StatusRunning)
{
	while (sdl3.SDL_PollEvent(&event[SDL3_EVENT_TYPE_OFFSET])) {
		if (*eventType == g.SDL_EVENT_QUIT)
			StatusRunning = false;

		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE)
				StatusRunning = false;
		}
	}

	loopStartTicks = sdl3.SDL_GetTicks();


	/*   PLAY MUSIC AND UPDATE THE SONG POSITION   */
	SoundtrackerUpdate();


	/*   DRAW THE MUSIC NOTES. (WE ONLY DRAW THE VISIBLE AREA)   */
	sdl3.SDL_LockTexture(texture, null, &pixels, &screenpitch);
	g.[pixels_p] = pixels;
	g.[pixels_screen_p] = pixels+(SCREEN_LINESIZE * 4);		// offset
	PrintMusicInfo();
	for (textY in (SCREEN_TEXTROWS-10) ..< (SCREEN_TEXTROWS-1))
		DrawTextLine(textY);
	sdl3.SDL_UnlockTexture(texture);
	sdl3.SDL_RenderTexture(renderer, texture, null, null);


	/*   ADD NEW NOTES TO THE ANALYZER   */
	UpdateAnalyzer();

	/*   DRAW THE ANALYZER LEVELS   */
	for (i in 0 ..< ANALYZER_NUM) {
		if (analyzerLevels[i] == 0)
			continue;

		int analyzerPos = 108 - analyzerLevels[i];

		levelSrcRect[0] = 0;
		levelSrcRect[1] = analyzerPos;
		levelSrcRect[3] = analyzerLevels[i];

		levelDestRect[0] = 367+(i*24);
		levelDestRect[1] = 600 + analyzerPos;
		levelDestRect[3] = analyzerLevels[i];
		sdl3.SDL_RenderTexture(renderer, levelTexture, levelSrcRect, levelDestRect);

		analyzerLevels[i] = analyzerLevels[i] - 2;
	}


	// sdl3.SDL_RenderLine(renderer, 800.0,  SCREEN_HEIGHT_F - 540.0, 1400.0, SCREEN_HEIGHT_F - 600.0);


	RenderCube();


	/*  PUSH A NEW FONT BALL INTO EXISTENCE   */
    if (frameCount % 10 == 0) {
		ballToShootIndex++;
		if (ballToShootIndex == NR_BALLS)
			ballToShootIndex = 0;
			
		int usableCounter = 0;
		while (!ShouldBallBeHidden(ballToShootIndex)) {
			ballToShootIndex++;
			if (ballToShootIndex == NR_BALLS)
				ballToShootIndex = 0;
			usableCounter++;
			if (usableCounter == NR_BALLS)
				break;
		}

		if (usableCounter != NR_BALLS) {
			byte newLetter = GetNewScrollLetter();

			if (newLetter == '<') {
				DisableAllBalls();
				newLetter = GetNewScrollLetter();
			}

			if (newLetter != ' ') {
				ballLetters[ballToShootIndex] = newLetter;

				b2Vec2 shootPos;
				shootPos.x = 1280.0f / PIXELS_PER_METER;
				shootPos.y = 600.0f / PIXELS_PER_METER;
				b2Rot shootRot;
				shootRot.c = 1.0f;
				shootRot.s = 0.0f;
				b2Vec2 shootVel;
				shootVel.x = -250.0f / PIXELS_PER_METER;
				shootVel.y = 0.0f;

				box2d.b2Body_Enable(ballBodies[ballToShootIndex]);    // a disabled body has no velocity, so enable it first
				box2d.b2Body_SetTransform(ballBodies[ballToShootIndex], shootPos, shootRot);
				box2d.b2Body_SetLinearVelocity(ballBodies[ballToShootIndex], shootVel);
				box2d.b2Body_SetAngularVelocity(ballBodies[ballToShootIndex], 0.0f);
			}
		} else {
			DisableAllBalls();
		}
    }


	/*   CHECK FOR FONT BALL REMOVAL AND GIVE IMPULSE   */
	for (b in 0 ..< NR_BALLS)
	{
		if (!box2d.b2Body_IsEnabled(ballBodies[b]))
			continue;
		if (ShouldBallBeHidden(b)) {
			box2d.b2Body_Disable(ballBodies[b]);
			continue;
		}

		b2Vec2 kickPos = box2d.b2Body_GetPosition(ballBodies[b]);
		float kickX = kickPos.x * PIXELS_PER_METER;
		float kickY = kickPos.y * PIXELS_PER_METER;
		if ((kickX < 550.0 and kickX > 530.0) and kickY < 250.0) {
			// The impulse is (60, 120) pixels per second. It turns with the rotation of the ball.
			b2Rot kickRot = box2d.b2Body_GetRotation(ballBodies[b]);
			b2Vec2 impulse;
			impulse.x = ((60.0f * kickRot.c) - (120.0f * kickRot.s)) / PIXELS_PER_METER;
			impulse.y = ((60.0f * kickRot.s) + (120.0f * kickRot.c)) / PIXELS_PER_METER;
			box2d.b2Body_ApplyLinearImpulseToCenter(ballBodies[b], impulse, true);
		}
	}


	/*   EVALUATE ALL BOX2D OBJECTS. AFTER THIS, THE NEW POSITIONS ARE USABLE.   */
	box2d.b2World_Step(world, timeStep, subSteps);


	/*   DRAW SMILEY   */
	smileyDestRect[0] = 800 - (sdl3.SDL_sin(smileyXRadians) * 80);
	smileyDestRect[1] = 515 - (sdl3.SDL_sin(smileyYRadians) * 160);
	smileyYRadians = smileyYRadians + 0.04;
	if (smileyYRadians > MATH_PI)
		smileyYRadians = smileyYRadians - MATH_PI;
	smileyXRadians = smileyXRadians + 0.03;
	if (smileyXRadians > MATH_2PI)
		smileyXRadians = smileyXRadians - MATH_2PI;
	sdl3.SDL_RenderTexture(renderer, smileyTexture, null, smileyDestRect);


	/*   DRAW FONT BALLS ON SCREEN   */
	for (b in 0 ..< NR_BALLS)
	{
		if (!box2d.b2Body_IsEnabled(ballBodies[b]))
			continue;

		b2Vec2 position = box2d.b2Body_GetPosition(ballBodies[b]);
		b2Rot rotation = box2d.b2Body_GetRotation(ballBodies[b]);
		float angle = box2d.b2Atan2(rotation.s, rotation.c);
		float angleDegrees = -angle * (180.0 / MATH_PI);

		fontDestRect[0] = position.x * PIXELS_PER_METER;
		fontDestRect[1] = SCREEN_HEIGHT - (position.y * PIXELS_PER_METER);

		byte theChar = ballLetters[b];
		fontSrcRect[0] = fontXOffsets[theChar];
		fontSrcRect[1] = fontYOffsets[theChar];
		sdl3.SDL_RenderTextureRotated(renderer, ballFontTexture, fontSrcRect, fontDestRect, angleDegrees, null, g.SDL_FLIP_NONE);
	}


	/*   DRAW ROTATING 3D OBJECT   */
	for (b in (CUBE_SIZE-1)..0)
	{
		b2Vec2 pointPos = box2d.b2Body_GetPosition(cubePointBodies[b]);
		ballDestRect[0] = pointPos.x * PIXELS_PER_METER;
		ballDestRect[1] = SCREEN_HEIGHT - (pointPos.y * PIXELS_PER_METER);
		sdl3.SDL_RenderTextureRotated(renderer, ballTexture, ballSrcRect, ballDestRect, 0.0, null, g.SDL_FLIP_NONE);
	}


	/*   DRAW THE MOVING WATER   */
	waterSrcRect[0] = waterEffectOffset;
	sdl3.SDL_RenderTexture(renderer, waterTexture, waterSrcRect, waterDestRect);
	waterEffectOffset = waterEffectOffset + 2;
	if (waterEffectOffset == 504)
		waterEffectOffset = 0;


	int currentTicks = sdl3.SDL_GetTicks() - loopStartTicks;
	if (currentTicks < debugBestTicks && currentTicks != 0)
		debugBestTicks = currentTicks;

	sdl3.SDL_RenderPresent(renderer);
	frameCount++;
}

sdl3.SDL_ShowCursor();
SoundtrackerFree();
box2d.b2DestroyWorld(world);
DestroyTextures();
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
FreeScreenBuffers();

#windows kernel32.SetThreadPriority(thread1Handle, oldThread1Prio);  // Priority of the thread back to the old value.
#windows kernel32.SetPriorityClass(processHandle, oldPriorityClass);

//string showStr = "Best innerloop time: " + debugBestTicks + "ms";
//sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_INFORMATION, "Message", showStr, null);
