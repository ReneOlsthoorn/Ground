// This is the GPU version of the spiral demo effect, using SDL3 with OpenGL. See gpu_spiral.g for the raylib version.
// Works on Windows and Linux.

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
void main() {
    vec2 center = iResolution.xy * 0.5;
    vec2 delta = center - gl_FragCoord.xy;
    float dist = length(delta);
    float theAngle = atan(delta.y, delta.x) * 3.0;
    //float c = step(0.5, sin(dist*(sin(iTime*0.5)*0.05) + theAngle + iTime*10.0) + 0.5);
    //float c = step(0.5, sin(dist*0.035 + theAngle + iTime*10.0) + 0.5);
    float c = step(0.5, sin(dist*0.007 + theAngle + iTime*10.0) + 0.5);
	fragColor = vec4(1.0, c, c, 1.0);
}`;

byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
bool StatusRunning = true;

sdl3.SDL_Init(g.SDL_INIT_VIDEO);
sdl3.SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3);
sdl3.SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 3);
sdl3.SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_CORE);
ptr window = sdl3.SDL_CreateWindow("Spiral effect done with GLSL", SCREEN_WIDTH, SCREEN_HEIGHT, g.SDL_WINDOW_OPENGL);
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
