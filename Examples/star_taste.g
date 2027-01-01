// Come Taste The Stars

#template raylib

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt
#windows #library kernel32 kernel32.dll

#define SHADER_OPACITY 0.30      // 0.0 = only the stars, 1.0 = only the shader.

byte* vsCode = `#version 330
in vec3 vertexPosition;
uniform mat4 mvp;
void main() { gl_Position = mvp * vec4(vertexPosition, 1.0); }`;


// See raylib_swirl.g. The alpha of fragColor is the opacity, so raylib blends it with the stars.
byte* fsSwirl = `#version 330
out vec4 fragColor;
uniform vec2 iResolution;
uniform float iTime;
uniform float iOpacity;
vec3 color = vec3(0.2, 0.5, 1.0);
vec3 t(vec2 uv)
{
    float i = sin(uv.x * 15.0 - uv.y * 2.0 * 3.14 + iTime * 3.0);
    float n = -clamp(i, -0.2, 0.0);
    return 3.5 * color * n;
}
void main()
{
    vec2 p = -1.0 + 2.0 * gl_FragCoord.xy / iResolution.xy;
    vec2 uv;
    float r = sqrt(dot(p, p));
    float a = atan( p.y * (0.3 + 0.1 * cos(iTime * 2.0 + p.y)),   p.x * (0.3 + 0.1 * sin(iTime + p.x))  ) + iTime;
    uv.x = iTime + 1.0 / (r + .01);
    uv.y = 4.0 * a / 3.1416;
    fragColor = vec4(t(uv) * r * r * 2.0, iOpacity);
}`;


// See raylib_circleblackwhite.g
byte* fsCircles = `#version 330
out vec4 fragColor;
uniform vec2 iResolution;
uniform float iTime;
uniform float iOpacity;
void main() {
    float dist = length(iResolution.xy * 0.5 - gl_FragCoord.xy);
	if (dist < min(iResolution.x, iResolution.y) * 0.40)
        discard;
    float c = 5.0 * cos(dist/27.0 - iTime*20.0);
    fragColor = vec4(c, c, c, iOpacity-0.2);
}`;


// See raylib_quantum.g
byte* fsQuantum = `#version 330
out vec4 fragColor;
uniform vec2 iResolution;
uniform float iTime;
uniform float iOpacity;
vec2 fragCoord = gl_FragCoord.xy;
float t;
#define P 6.283185307
vec3 SpectrumPoly(in float x) {
    return (vec3( 1.220023e0,-1.933277e0, 1.623776e0)+(vec3(-2.965000e1, 6.806567e1,-3.606269e1)+(vec3( 5.451365e2,-7.921759e2, 6.966892e2)+(vec3(-4.121053e3, 4.432167e3,-4.463157e3)+(vec3( 1.501655e4,-1.264621e4, 1.375260e4)+(vec3(-2.904744e4, 1.969591e4,-2.330431e4)+(vec3( 3.068214e4,-1.698411e4, 2.229810e4)+(vec3(-1.675434e4, 7.594470e3,-1.131826e4)+ vec3( 3.707437e3,-1.366175e3, 2.372779e3)*x)*x)*x)*x)*x)*x)*x)*x)*x;
}
mat2 rot(in float a) { return mat2(cos(a),sin(a),-sin(a),cos(a)); }
float box(in vec3 p, in float s) { p = abs(p) - s; return max(p.x,max(p.y,p.z)); }
float cyl(in vec3 p, in float h) { return length(p.xz) - h; }
float df(in vec3 p) {
    vec3 pp = p;
    float d = 10e9;
    for(int i = 0; i < 15; i++) {
        d = min(d, cyl(p, -.002));
        p.xy *= rot(P/3. + t + length(p)*2.);
        p.z = abs(p.z) - .5;
        p.xz *= rot(P/3. - t + length(p)*5.1);
        p.x = abs(p.x) - .5;
    }
    return max(d, box(pp, .75));
}
#define LIM .001
#define MAX_D 5.
#define MAX_IT 50
int rm(in vec3 c, in vec3 r) {
    vec3 p = c;
    int it = 0;
    bool hit = false;
    for(int i = 0; i < MAX_IT; i++) {
        float d = df(p);
        if(d < LIM || distance(c,p) > MAX_D) break;
        p += d*r;
        it = i;
    }
    return it;
}
vec3 plane2sphere(in vec2 p) {
    float t = -4./(dot(p,p) + 4.);
    return vec3(-p*t, 1. + 2.*t);
}
void main() {
    vec2 st = (fragCoord.xy - iResolution.xy*.5)/iResolution.y;
    t = iTime*.25 + 3.;
    vec3 c = vec3(0.,0.,0.);
    vec3 r = normalize(vec3(st,1.));
    r = plane2sphere(st*12.);
    r.xy *= rot(t);
    r.xz *= rot(t);
    r.yz *= rot(t);
    int it = rm(c,r);
    float s = pow(float(it)*.02,2.);
    vec3 color = mix(vec3(0.), SpectrumPoly((max(1.-s,.55))), s*1.);
    color = mix(color*1., vec3(1.), s);
    fragColor = vec4(color, iOpacity);
}`;



byte* fsCosmic = `#version 330
out vec4 fragColor;
uniform vec2 iResolution;
uniform float iTime;
uniform float iOpacity;
#define BURST
#define NUM_LAYERS 5.
mat2 Rot(float a) {
    float s=sin(a), c=cos(a);
    return mat2(c,-s,s,c);
}
float Star(vec2 uv, float a, float sparkle) {
    vec2 av1 = abs(uv);
 	vec2 av2 = abs(uv*Rot(a));
    vec2 av = min(av1, av2);
    vec3 col = vec3(0);
    float d = length(uv);
    float star = av1.x*av1.y;
    star = max(av1.x*av1.y, av2.x*av2.y);
    star = max(0., 1.-star*1e3);
    float m = min(5., 1e-2/d);
    return m+pow(star, 4.)*sparkle;
}
float Hash21(vec2 p) {
    p = fract(p*vec2(123.34,145.54));
    p += dot(p, p+45.23);
    return fract(p.x*p.y);
}
vec3 StarLayer(vec2 uv, float t, float sparkle) {
    vec2 gv = fract(uv)-.5;
    vec2 id = floor(uv);
	vec3 col = vec3(0);    
    #ifndef BURST
    t = 0.;
    #endif
    for(int y=-1; y<=1; y++) {
        for(int x=-1; x<=1; x++) {
            vec2 offs = vec2(x, y);
            float n = Hash21(id-offs);
			vec3 N = fract(n*vec3(10,100,1000));
            vec2 p = (N.xy-.5)*.7;
            float brightness = Star(gv-p+offs, n*6.2831+t, sparkle);
            vec3 star = brightness*vec3(.6+p.x, .4, .6+p.y)*N.z*N.z;
            star *= 1.+sin((t+n)*20.)*smoothstep(sin(t)*.5+.5, 1., fract(10.*n));
            float d = length(gv+offs);
            col += star*smoothstep(1.5, .8, d);
        }
    }
    return col;
}
void main()
{
    vec2 fragCoord = gl_FragCoord.xy;
    vec2 uv = (fragCoord-.5*iResolution.xy)/iResolution.y;
	float t = -iTime*.3;
    float twirl = sin(t*.1);
    twirl *= twirl*twirl*sin(dot(uv,uv));
    uv *= Rot(-t*.2);
    uv *= 2.+sin(t*.05);
    vec3 col = vec3(0);
    float speed = -.2;
    #ifdef BURST
    speed = .1;
    float bla = sin(t+sin(t+sin(t)*.5))*.5+.5;
    float d = dot(uv,uv);
    float a = atan(uv.x, uv.y);
    uv /= d;
    float burst = sin(iTime*.05);
    uv *= burst+.2;
    #endif
    float stp = 1./NUM_LAYERS;
    for(float i=0.; i<1.; i+=stp) {
    	float lt = fract(t*speed+i);
        float scale = mix(10., .25, lt);
        float fade = smoothstep(0., .4, lt)*smoothstep(1., .95, lt); 
        vec2 sv = uv*scale+i*134.53;
        //sv.x += t;
        col += StarLayer(sv, t, fade)*fade;
    }
    #ifdef BURST
    //t = iTime*.5;
    float burstFade = smoothstep(0., .02, abs(burst));
    float size = .9*sin(t)+1.;
    size = max(size, sqrt(size));
    float fade = size/d;
    col *= mix(1., fade, burstFade);
    col += fade*.2*vec3(1., .5, .1)*bla*burstFade;
    t*=1.5;
    float rays = sin(a*5.+t*3.)-cos(a*7.-t);
    rays *= sin(a+t+sin(a*4.)*10.)*.5+.5;
    col += rays*bla*.1*burstFade;
    col += 1.-burstFade;
    #else
    col *= 4.;
    #endif
    fragColor = vec4(col, iOpacity+0.05);
}`;

#windows ptr processHandle = kernel32.GetCurrentProcess();
#windows int oldPriorityClass = kernel32.GetPriorityClass(processHandle);
#windows kernel32.SetPriorityClass(processHandle, HIGH_PRIORITY_CLASS);
#windows ptr thread1Handle = kernel32.GetCurrentThread();
#windows int oldThread1Prio = kernel32.GetThreadPriority(thread1Handle);
#windows kernel32.SetThreadPriority(thread1Handle, g.THREAD_PRIORITY_TIME_CRITICAL);  // Realtime priority gives us the best chance for 60hz screenrefresh.

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Come Taste The Stars");
raylib.SetTargetFPS(60);
raylib.HideCursor();
raylib.InitAudioDevice();

asm data {texture_p dq 0}
raylib_Image starsImage = raylib.LoadImage(GC_CurrentExeDir + "/image/come_taste_the_stars.png");
if (starsImage.data == null) {
	while (!raylib.WindowShouldClose()) {
		raylib.BeginDrawing();
		raylib.ClearBackground(COLOR_WHITE);
		raylib.DrawText("The image file cannot be found!", 20, 20, 30, COLOR_BLACK);
		raylib.EndDrawing();
	}
	raylib.CloseAudioDevice();
	raylib.CloseWindow();
	return;
}
// The png has a palette. LoadImageColors converts it to 32-bit pixels. Raylib colors are 0xAABBGGRR.
ptr starsColors = raylib.LoadImageColors(starsImage);
raylib.UnloadImage(starsImage);
g.[texture_p] = starsColors;
u32[1024,1024] ThePicture = g.[texture_p];

int arraySize = SCREEN_WIDTH * SCREEN_HEIGHT * 8 * 2;
int[] precalcValues = cruntime.calloc(1, arraySize);

// The screen is drawn in the pixels array, which is copied to this texture every frame.
u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
pixels = cruntime.calloc(1, SCREEN_WIDTH * SCREEN_HEIGHT * 4);
raylib_Image screenImage;
screenImage.data = pixels;
screenImage.width = SCREEN_WIDTH;
screenImage.height = SCREEN_HEIGHT;
screenImage.mipmaps = 1;
screenImage.format = PIXELFORMAT_UNCOMPRESSED_R8G8B8A8;
raylib_Texture2D texture = raylib.LoadTextureFromImage(screenImage);

raylib_Shader swirlShader = raylib.LoadShaderFromMemory(vsCode, fsSwirl);
raylib_Shader circlesShader = raylib.LoadShaderFromMemory(vsCode, fsCircles);
raylib_Shader quantumShader = raylib.LoadShaderFromMemory(vsCode, fsQuantum);
raylib_Shader cosmicShader = raylib.LoadShaderFromMemory(vsCode, fsCosmic);
f32[2] resolution = [SCREEN_WIDTH, SCREEN_HEIGHT];
f32 shaderOpacity = SHADER_OPACITY;
raylib.SetShaderValue(swirlShader, raylib.GetShaderLocation(swirlShader, "iResolution"), resolution, SHADER_UNIFORM_VEC2);
raylib.SetShaderValue(swirlShader, raylib.GetShaderLocation(swirlShader, "iOpacity"), &shaderOpacity, SHADER_UNIFORM_FLOAT);
raylib.SetShaderValue(circlesShader, raylib.GetShaderLocation(circlesShader, "iResolution"), resolution, SHADER_UNIFORM_VEC2);
raylib.SetShaderValue(circlesShader, raylib.GetShaderLocation(circlesShader, "iOpacity"), &shaderOpacity, SHADER_UNIFORM_FLOAT);
raylib.SetShaderValue(quantumShader, raylib.GetShaderLocation(quantumShader, "iResolution"), resolution, SHADER_UNIFORM_VEC2);
raylib.SetShaderValue(quantumShader, raylib.GetShaderLocation(quantumShader, "iOpacity"), &shaderOpacity, SHADER_UNIFORM_FLOAT);
raylib.SetShaderValue(cosmicShader, raylib.GetShaderLocation(cosmicShader, "iResolution"), resolution, SHADER_UNIFORM_VEC2);
raylib.SetShaderValue(cosmicShader, raylib.GetShaderLocation(cosmicShader, "iOpacity"), &shaderOpacity, SHADER_UNIFORM_FLOAT);
int swirlTimeLocation = raylib.GetShaderLocation(swirlShader, "iTime");
int circlesTimeLocation = raylib.GetShaderLocation(circlesShader, "iTime");
int quantumTimeLocation = raylib.GetShaderLocation(quantumShader, "iTime");
int cosmicTimeLocation = raylib.GetShaderLocation(cosmicShader, "iTime");

int frameCount = 0;
bool StatusRunning = true;
int loopStartTicks = 0;
int debugBestTicks = 0xffff;
bool thread1Busy = false;
bool thread2Busy = false;
int offsetCounter = 0;


class Vector2d {
	float x;
	float y;
	function Length() : float {
		float mult = (this.x * this.x)+(this.y * this.y);
		float result = gc.sqrt(mult);
		return result;
	}
}

// The clib include has no atan2, so use the x87 instruction. This works on both Linux and Windows.
function ArcTan2(float dy, float dx) : float {
	float angle;
	asm {
		fld    qword [dy@ArcTan2]
		fld    qword [dx@ArcTan2]
		fpatan
		fstp   qword [angle@ArcTan2]
	}
	return angle;
}

function validRadian(float radian) : float {
	float valid = radian;
	while (valid > 6.283185307) {
		valid = valid - 6.283185307;
	}
	while (valid < 0.0) {
		valid = valid + 6.283185307;
	}
	return valid;
}

function Precalc_loop(int y) {
	Vector2d vect = Vector2d(0, SCREEN_HEIGHT_D2 - y);
	for (x in 0 ..< SCREEN_WIDTH) {
		vect.x = SCREEN_WIDTH_D2 - x;
		float length = vect.Length();

		float radAngle = ArcTan2(vect.y, vect.x);
		float anglePosition = (validRadian(radAngle) * 512.0) / 3.141592;

		float distance = (100.0 * 200.0) / (( length * 0.4 ) + 20.0);
		int dist = distance;
		int anglePosInt = anglePosition + 1024;

		int index = y * SCREEN_WIDTH * 2;
		index = index + (x*2);
		precalcValues[index] = dist;
		precalcValues[index+1] = anglePosInt;
	}
}

bool gotoSun = false;


function Draw_loop(int y) {
	int index = y * SCREEN_WIDTH * 2;
	u32* pixelBase = &pixels[0, y];
	int pictureOffsetX = frameCount << 1;
	int pictureOffsetY = offsetCounter;

	for (x in 0 ..< SCREEN_WIDTH) {
		int dist = precalcValues[index];
		int anglePosInt = precalcValues[index+1];

		int posX = (anglePosInt + pictureOffsetX) and 0x3ff;
		int posY = (dist + pictureOffsetY);
		if (gotoSun) {
			if (posY > 1023)
				posY = 1023;
		} else {
			if (posY > 888)
				posY = posY - 888;
		}
		
		if (!gotoSun) {
			if (dist > 888)
				*pixelBase = 0xff000000;
			else
				*pixelBase = ThePicture[posX, posY];
		}
		else
			*pixelBase = ThePicture[posX, posY];

		index = index + 2;
		pixelBase = pixelBase + 4;
	}
}

for (int y = 0; y < SCREEN_HEIGHT; y++)
	Precalc_loop(y);


function writeCentered(int y, string text) {
	int x = (SCREEN_WIDTH - raylib.MeasureText(text, 30)) / 2;
	raylib.DrawText(text, x+2, y+2, 30, COLOR_BLACK);
	raylib.DrawText(text, x, y, 30, 0xffe0e0ef);    // Raylib colors are 0xAABBGGRR.
}

function SpaceWrite(int frameTime, string skyWrite) {
	if (frameCount > frameTime and frameCount < (frameTime+480))
		writeCentered(348, skyWrite);
}

function RenderTexts() {
	//string currentFrame = "frame: " + frameCount;
	//raylib.DrawText(currentFrame, 10, 10, 30, 0xffe0e0ef);    // Raylib colors are 0xAABBGGRR.

	SpaceWrite(433,  "Flying through Space is a Bliss");
	SpaceWrite(1380, "You feel the Eternity");
	SpaceWrite(2308, "You feel the pull from the Stars");
	SpaceWrite(3227, "Large Energy masses that curve Space and Time");
	SpaceWrite(4606, "You feel like the fastest Mosquito");
	SpaceWrite(5533, "Come Taste the Stars");
	SpaceWrite(6450, "Anywhere is Your Home");
	SpaceWrite(7371, "Master Of The Universe");
	SpaceWrite(8290, "You go deeper and deeper in the Abyss");
	SpaceWrite(10136,"Who can defy you? You are Power!");
	SpaceWrite(11746,"The very top of Creation");
	SpaceWrite(12667,"You will Conquer and Colonize!");
	SpaceWrite(13700,"Ai...");

	if (frameCount > 14200)
		StatusRunning = false;
}

// Draws a shader over the stars, starting at frameTime and lasting for duration frames (60 frames = 1 second).
function SpaceShader(int frameTime, int duration, raylib_Shader shader, int timeLocation) {
	if (frameCount > frameTime and frameCount < (frameTime+duration)) {
		f32 t = (frameCount - frameTime) / 60.0;
		raylib.SetShaderValue(shader, timeLocation, &t, SHADER_UNIFORM_FLOAT);
		raylib.BeginShaderMode(shader);
		raylib.DrawRectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT, COLOR_WHITE);
		raylib.EndShaderMode();
	}
}

function RenderShaders() {
	//SpaceShader(50, 450,  quantumShader, quantumTimeLocation);
	//SpaceShader(50, 450,  cosmicShader, cosmicTimeLocation);

	SpaceShader(433,  1400, swirlShader, swirlTimeLocation);
	SpaceShader(2000, 3500, quantumShader, quantumTimeLocation);
	SpaceShader(6000, 2700, cosmicShader, cosmicTimeLocation);
	SpaceShader(9000, 1000, circlesShader, circlesTimeLocation);
	SpaceShader(11000, 2600, quantumShader, quantumTimeLocation);
}

function Thread2() {
	while (StatusRunning) {
		if (thread2Busy) {
			for (int y = (SCREEN_HEIGHT / 2); y < SCREEN_HEIGHT; y++)
				Draw_loop(y);
			thread2Busy = false;
		}
	}
}

#windows  GC_CreateThread(Thread2);
#linux    GC_Clone(Thread2);

raylib_Music music = raylib.LoadMusicStream(GC_CurrentExeDir + "/sound/mod/stardust memory.mod");
raylib.PlayMusicStream(music);

//frameCount = 3*888;  // speed up seeing the sun.
while (StatusRunning)
{
	raylib.UpdateMusicStream(music);

	// Thread2 calculates the lower half of the screen, while the main thread does the upper half.
	thread1Busy = StatusRunning;
	thread2Busy = StatusRunning;
	loopStartTicks = raylib.GetTime() * 1000.0;

	if (thread1Busy) {
		for (y = 0; y < (SCREEN_HEIGHT / 2); y++)
			Draw_loop(y);
		thread1Busy = false;
	}
	while (thread2Busy) { }

	int currentTicks = (raylib.GetTime() * 1000.0) - loopStartTicks;
	if (currentTicks < debugBestTicks && currentTicks != 0)
		debugBestTicks = currentTicks;

	raylib.UpdateTexture(texture, pixels);

	raylib.BeginDrawing();
	raylib.DrawTexture(texture, 0, 0, COLOR_WHITE);
	RenderShaders();
	RenderTexts();
	raylib.EndDrawing();

	frameCount++;
	offsetCounter = offsetCounter + 4;
	if (!gotoSun) {
		if (offsetCounter >= 888) {
			offsetCounter = offsetCounter - 888;
			if (frameCount >= 13400)
				gotoSun = true;
		}
	} else {
		if (offsetCounter > 1023)
			offsetCounter = 1023;
	}

	if (raylib.WindowShouldClose())    // window closed or Escape pressed
		StatusRunning = false;
}

raylib.UnloadMusicStream(music);
raylib.CloseAudioDevice();
raylib.UnloadShader(swirlShader);
raylib.UnloadShader(circlesShader);
raylib.UnloadShader(quantumShader);
raylib.UnloadShader(cosmicShader);
raylib.UnloadTexture(texture);
raylib.UnloadImageColors(starsColors);
raylib.ShowCursor();
raylib.CloseWindow();

cruntime.free(precalcValues);
cruntime.free(pixels);

#windows kernel32.SetThreadPriority(thread1Handle, oldThread1Prio);  // Priority of the thread back to the old value.
#windows kernel32.SetPriorityClass(processHandle, oldPriorityClass);

//string showStr = "Best innerloop time: " + debugBestTicks + "ms";
//raylib.TraceLog(3, showStr);
