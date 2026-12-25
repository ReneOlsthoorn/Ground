// This is the GPU version of the fireworks demo effect, using SDL3 with OpenGL. See gpu_fireworks.g for the raylib version.
// Works on Windows and Linux.
// This is taken from the tutorial of the youtube channel "Art of Code". It is not optimized.

#template sdl3
#include graphics_defines1280x720.g
#library sdl3 sdl3.dll SDL3
#include opengl_sdl3.g

// One triangle that is bigger than the window, so every pixel is handled by the fragment shader.
byte* vsCode = `#version 330 core
void main() {
    vec2 pos = vec2((gl_VertexID == 1) ? 3.0 : -1.0, (gl_VertexID == 2) ? 3.0 : -1.0);
    gl_Position = vec4(pos, 0.0, 1.0);
}`;

byte* fsCode = `#version 330 core
out vec4 fragColor;
uniform vec2 iResolution;
uniform float iTime;

#define NUM_EXPLOSIONS 5.0
#define NUM_PARTICLES 75.0

vec2 Hash12(float t) {
    float x = fract(sin(t*674.3) * 453.2);
    float y = fract(sin((t+x)*714.3) * 263.2);
    return vec2(x,y);
}

vec2 Hash12_Polar(float t) {
    float a = fract(sin(t*674.3) * 453.2) * 6.2832;
    float d = fract(sin((t+a)*714.3) * 263.2);
    return vec2(sin(a), cos(a)) * d;
}

float Explosion(vec2 uv, float t) {
    float sparks = 0.0;
    for (float i=0.0; i<NUM_PARTICLES; i++) {
        vec2 dir = Hash12_Polar((i+1.0)) * 0.5;
        float d = length(uv - dir * t);
        float brightness = mix(0.0005, 0.001, smoothstep(0.05, 0.0, t));
        brightness *= (sin(t*20.0 + i) * 0.5) + 0.5;
        brightness *= smoothstep(1.0, 0.75, t);
        sparks += brightness/d;
    }
    return sparks;
}

void main() {
    vec2 fragCoord = gl_FragCoord.xy;
    vec2 uv = (fragCoord - 0.5*iResolution.xy) / iResolution.y;

    vec3 col = vec3(0.0);

    for (float i=0.0; i<NUM_EXPLOSIONS; i++) {
        float t = iTime+i/NUM_EXPLOSIONS;
        float ft = floor(t);
        vec3 color = sin(4. * (vec3(.34,.54,.43) * ft)) *.25 +.75;
        vec2 offs = Hash12(i+1.+ft) - 0.5;
        offs *= vec2(1.77,1.);
        //col += 0.001/length(uv-offs);
        col += Explosion(uv - offs, fract(t)) * color;
    }
    col *= 2.0;

	fragColor = vec4(col, 1.0);
}`;

byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
bool StatusRunning = true;

sdl3.SDL_Init(g.SDL_INIT_VIDEO);
sdl3.SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3);
sdl3.SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 3);
sdl3.SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_CORE);
ptr window = sdl3.SDL_CreateWindow("Fireworks effect done with GLSL", SCREEN_WIDTH, SCREEN_HEIGHT, g.SDL_WINDOW_OPENGL);
ptr context = sdl3.SDL_GL_CreateContext(window);
if (context == null) { SimpleMessage("OpenGL 3.3 is not available!"); return; }
LoadOpenGL();
sdl3.SDL_GL_SetSwapInterval(1);
sdl3.SDL_HideCursor();

i32 screenWidth = SCREEN_WIDTH;
i32 screenHeight = SCREEN_HEIGHT;
sdl3.SDL_GetWindowSizeInPixels(window, &screenWidth, &screenHeight);
opengl.glViewport(0, 0, screenWidth, screenHeight);

u32 shader = LoadShaderProgram(vsCode, fsCode);
if (shader == 0) { SimpleMessage("The shader cannot be loaded!"); return; }
opengl.glUseProgram(shader);
int resolutionLocation = opengl.glGetUniformLocation(shader, "iResolution");
int timeLocation = opengl.glGetUniformLocation(shader, "iTime");
opengl.glUniform2f(resolutionLocation, screenWidth, screenHeight);

// OpenGL core needs a vertex array to draw, even when it is empty.
u32 vertexArray = 0;
opengl.glGenVertexArrays(1, &vertexArray);
opengl.glBindVertexArray(vertexArray);

while (StatusRunning) {
	while (sdl3.SDL_PollEvent(&event[0])) {
		if (*eventType == g.SDL_EVENT_QUIT)
			StatusRunning = false;

		if (*eventType == g.SDL_EVENT_KEY_DOWN) {
			if (*eventScancode == g.SDL_SCANCODE_ESCAPE)
				StatusRunning = false;
		}
	}

	f32 t = sdl3.SDL_GetTicks() / 1000.0;
	opengl.glUniform1f(timeLocation, t);
	opengl.glDrawArrays(GL_TRIANGLES, 0, 3);
	sdl3.SDL_GL_SwapWindow(window);
}

opengl.glDeleteVertexArrays(1, &vertexArray);
opengl.glDeleteProgram(shader);
sdl3.SDL_GL_DestroyContext(context);
sdl3.SDL_ShowCursor();
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
