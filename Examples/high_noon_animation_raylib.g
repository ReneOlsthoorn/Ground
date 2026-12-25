
int[] moveAnimation = [1,2,3,4,5,6] asm;
int[] shootAnimation = [7,7,8,8] asm;
int[] deathAnimation = [4,4,-4,-4,4,4,-4,-4,4,4,-4,-4,4,4,-4,-4,9,9,9, 10,10,10, 12,12,12] asm;
int[] aftershootAnimation = [8,8,7,7] asm;

byte[COWBOY_FRAMES] frames = [ 
0b...XX...,
0b.XXXXXX.,
0b...XX...,
0b...X....,
0b.XXXXXX.,
0b.X.XX.X.,
0bX..XX..X,
0bX..XX..X,
0bX..XX..X,
0b..XXXX..,
0b..XXXX..,
0b.XX..XX.,
0b.X....X.,
0b.X....X.,
0b.X....X.,
0bXX....XX,

0b...XX...,
0b.XXXXXX.,
0b...XX...,
0b...X....,
0b...XX...,
0b..XXXX..,
0b..XXXX..,
0b..XXX.X.,
0b.X.XX..X,
0bX..XX..X,
0bX..XX...,
0b...X.X..,
0b..X...X.,
0b.X....X.,
0b.X....X.,
0b..X...XX,

0b...XX...,
0b.XXXXXX.,
0b...XX...,
0b...X....,
0b...XX...,
0b...XX...,
0b..XXXX..,
0b..XXX.X.,
0b.X.XX.X.,
0b.X.XX.X.,
0b...XX...,
0b...X.X..,
0b...X..X.,
0b..XX..X.,
0b..X...X.,
0b......XX,

0b...XX...,
0b.XXXXXX.,
0b...XX...,
0b...X....,
0b...XX...,
0b...XXX..,
0b..XXXX..,
0b..XXXX..,
0b..XXXX..,
0b.X.XXX..,
0b...XXX..,
0b....XX..,
0b...XXX..,
0b..XXXX..,
0b.....X..,
0b.....XX.,

0b...XX...,
0b.XXXXXX.,
0b...XX...,
0b...X....,
0b...XX...,
0b..XXXX..,
0b..XXXX..,
0b.XXXXXX.,
0b..XXX.X.,
0b...XX.X.,
0b...XX.X.,
0b...X.X..,
0b...X.X..,
0b...X.XX.,
0b...X....,
0b...XX...,

0b...XX...,
0b.XXXXXX.,
0b...XX...,
0b...X....,
0b...XX...,
0b..XXXX..,
0b..XXXX..,
0b.X.XX.X.,
0b.X.XX.X.,
0b.X.XX.XX,
0b..XXX...,
0b..X..X..,
0b.X....X.,
0b.X....X.,
0b.X....XX,
0b.XX.....,

0b...XX...,
0b.XXXXXX.,
0b...XX...,
0b...X....,
0b...XX...,
0b..XXXX..,
0b..XXXX..,
0b.X.XX.X.,
0bX..XX..X,
0bX..XX..X,
0b...XX...,
0b..X.X...,
0b.X...X..,
0b.X...X..,
0bX.....X.,
0bXX....XX,

0b..XX....,
0b.XXXXX..,
0b..XX....,
0b..X.....,
0b..XX....,
0b..XXX...,
0b..XXXXX.,
0b.XXX..XX,
0b.XXX....,
0b.XXX....,
0b..XX....,
0b..XX....,
0b.X..X...,
0b.X..X...,
0b.X..XX..,
0b.XX.....,

0b.XX.....,
0bXXXXX...,
0b.XX.....,
0b.X......,
0b.XX...X.,
0b.XXXXXXX,
0bXXXXXXX.,
0bXXX.....,
0bXXX.....,
0bXXX.....,
0bXXX.....,
0b.XXX....,
0b.X.X....,
0b.X..X...,
0b.X..X...,
0b.XX.XX..,

0b.....XX.,
0b...XXXXX,
0b.....XX.,
0b.....XX.,
0b....XXX.,
0b...XXXX.,
0b...XXXX.,
0b...XX.X.,
0b..XXX.X.,
0b..XXX.XX,
0b..XXXX..,
0b..X..X..,
0b..X..X..,
0b.X..X...,
0bXX.XX...,
0bX.......,

0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b.......X,
0b.....XXX,
0b....XXXX,
0b..XXX...,
0bXXX.....,
0bX.......,

0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b....XXXX,
0b.XXXXXXX,
0bXXXX...X,
0bXXXX....,
0bX.X.....,
0b.X......,
0bX.......,
0b........,

0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b.......X,
0b.....XXX,
0bX...XXXX,
0bXXXXXXXX,
0bXXXXXXXX,

0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0bX.......,
0bXXX.....,
0bXXXX..XX,
0bXXXXXXXX,
0bXXXXX.XX,

0b........,
0b........,
0b........,
0b........,
0b..XXXX..,
0b..XXXX..,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,
0b........,

0b...XX...,
0b...XX...,
0b...XX...,
0b..XXXX..,
0b..XXXX..,
0b..XXXX..,
0b.XXXXXX.,
0b.XXXXXX.,
0b.XXXXXX.,
0bXXXXXXXX,
0bXXXXXXXX,
0b...XX...,
0b...XX...,
0b...XX...,
0b...XX...,
0b...XX...

] asm;


// All frames are placed below each other in one texture. The pixels are white, so the color can be given when drawing.
#define FRAME_BULLET 14
#define FRAME_TREE 15

u32[COWBOY_WIDTH, COWBOY_FRAMES] cowboyPixels = [ ] asm;
for (y in 0 ..< COWBOY_FRAMES) {
	for (x in 0 ..< COWBOY_WIDTH) {
		if (gc.BitValue(frames[y], 7-x) == 1)
			cowboyPixels[x,y] = COLOR_WHITE;
	}
}

raylib_Image framesImage;
framesImage.data = cowboyPixels;
framesImage.width = COWBOY_WIDTH;
framesImage.height = COWBOY_FRAMES;
framesImage.mipmaps = 1;
framesImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D framesTexture = raylib.LoadTextureFromImage(framesImage);
raylib.SetTextureFilter(framesTexture, TEXTURE_FILTER_POINT);

// Raylib colors are 0xAABBGGRR.
#define COLOR_PLAYER1 0xffFF5144
#define COLOR_PLAYER2 0xffffffff
u32[8] treeColors = [
	0xff42F4FF,  // yellow
	0xff44E23A,  // green
	0xff4759FF,  // light red
	0xff4A4848,  // grey
	0xffFFFFFF,  // white
	0xffFFED3A,  // cyan
	0xffFF64FF,  // pink
	0xffFF5346   // blue
];

raylib_Rectangle srcRect = raylib_Rectangle(0.0f, 0.0f, 8.0f, 16.0f);
raylib_Rectangle destRect = raylib_Rectangle(0.0f, 0.0f, 8.0f, 16.0f);
raylib_Vector2 origin = raylib_Vector2(0.0f, 0.0f);

// The playfield is 256x180. Each pixel of it is 5x4 pixels on the screen.
function drawFrame(int frameNr, bool faceRight, float x, float y, u32 color) {
	// Use whole screen pixels. An int is rounded to the nearest number and the +0.1 always rounds a half up.
	int screenX = (x * SCALE_X) + 0.1;
	int screenY = (y * SCALE_Y) + 0.1;

	srcRect.y = frameNr * COWBOY_HEIGHT;
	if (faceRight)
		srcRect.width = COWBOY_WIDTH;
	else
		srcRect.width = -COWBOY_WIDTH;    // a negative width mirrors the picture
	destRect.x = screenX;
	destRect.y = screenY;
	destRect.width = COWBOY_WIDTH * SCALE_X;
	destRect.height = COWBOY_HEIGHT * SCALE_Y;
	raylib.DrawTexturePro(framesTexture, srcRect, destRect, origin, 0.0f, color);
}


// SOUND RELATED

raylib_Wave waveShoot = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/explosion4.wav");
raylib_Sound soundShoot = raylib.LoadSoundFromWave(waveShoot);
raylib.UnloadWave(waveShoot);
raylib_Wave waveHit = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hit3.wav");
raylib_Sound soundHit = raylib.LoadSoundFromWave(waveHit);
raylib.UnloadWave(waveHit);
raylib_Wave waveSelect = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/select.wav");
raylib_Sound soundSelect = raylib.LoadSoundFromWave(waveSelect);
raylib.UnloadWave(waveSelect);
raylib_Wave waveHurt = raylib.LoadWave(GC_CurrentExeDir + "/sound/sfxr/hurt.wav");
raylib_Sound soundHurt = raylib.LoadSoundFromWave(waveHurt);
raylib.UnloadWave(waveHurt);

function playShoot() { raylib.PlaySound(soundShoot); }
function playHit() { raylib.PlaySound(soundHit); }
function playHurt() { raylib.PlaySound(soundHurt); }
function playBeep() {
	// This is called every frame while a player walks against the border. PlaySound() would restart the sound each time.
	if not (raylib.IsSoundPlaying(soundSelect))
		raylib.PlaySound(soundSelect);
}


// BACKGROUND RELATED

function DrawBackground() {
	raylib.ClearBackground(0xff0011C6);
	raylib.DrawRectangle(BORDERSIZE_HORIZONTAL, BORDERSIZE_VERTICAL, SCREEN_WIDTH - (2*BORDERSIZE_HORIZONTAL), SCREEN_HEIGHT - (2*BORDERSIZE_VERTICAL), 0xff00AAB7);
}
