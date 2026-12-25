// OpenGL 3.3 functions for programs that use SDL3. Works on Windows and Linux.
// Include this file after the "#library sdl3" line.
//
// OpenGL functions are not in a normal library that can be linked: the videodriver has them and you must ask for
// their addresses at runtime. Usage:
//   1. SDL_CreateWindow with the SDL_WINDOW_OPENGL flag and SDL_GL_CreateContext.
//   2. LoadOpenGL();   This fills all the opengl_gl... addresses below.
//   3. Call the functions with the opengl prefix, like: opengl.glUseProgram(program);

#define SDL_GL_DOUBLEBUFFER 5
#define SDL_GL_CONTEXT_MAJOR_VERSION 17
#define SDL_GL_CONTEXT_MINOR_VERSION 18
#define SDL_GL_CONTEXT_PROFILE_MASK 20
#define SDL_GL_CONTEXT_PROFILE_CORE 1

#define GL_TRIANGLES 0x0004
#define GL_COLOR_BUFFER_BIT 0x4000
#define GL_FRAGMENT_SHADER 0x8B30
#define GL_VERTEX_SHADER 0x8B31
#define GL_COMPILE_STATUS 0x8B81
#define GL_LINK_STATUS 0x8B82

dll opengl function glViewport(i32 x, i32 y, i32 width, i32 height);
dll opengl function glClearColor(f32 red, f32 green, f32 blue, f32 alpha);
dll opengl function glClear(u32 mask);
dll opengl function glCreateShader(u32 shaderType) : u32;
dll opengl function glShaderSource(u32 shader, i32 count, ptr strings, ptr lengths);
dll opengl function glCompileShader(u32 shader);
dll opengl function glGetShaderiv(u32 shader, u32 pname, ptr params);
dll opengl function glGetShaderInfoLog(u32 shader, i32 maxLength, ptr length, ptr infoLog);
dll opengl function glDeleteShader(u32 shader);
dll opengl function glCreateProgram() : u32;
dll opengl function glAttachShader(u32 program, u32 shader);
dll opengl function glLinkProgram(u32 program);
dll opengl function glGetProgramiv(u32 program, u32 pname, ptr params);
dll opengl function glUseProgram(u32 program);
dll opengl function glDeleteProgram(u32 program);
dll opengl function glGetUniformLocation(u32 program, ptr name) : i32;
dll opengl function glUniform1f(i32 location, f32 v0);
dll opengl function glUniform2f(i32 location, f32 v0, f32 v1);
dll opengl function glGenVertexArrays(i32 n, ptr arrays);
dll opengl function glBindVertexArray(u32 vertexArray);
dll opengl function glDeleteVertexArrays(i32 n, ptr arrays);
dll opengl function glDrawArrays(u32 mode, i32 first, i32 count);

// The addresses. On Windows a dll function is called with: call [opengl_glClear]
asm data {
align 8
opengl_glViewport dq 0
opengl_glClearColor dq 0
opengl_glClear dq 0
opengl_glCreateShader dq 0
opengl_glShaderSource dq 0
opengl_glCompileShader dq 0
opengl_glGetShaderiv dq 0
opengl_glGetShaderInfoLog dq 0
opengl_glDeleteShader dq 0
opengl_glCreateProgram dq 0
opengl_glAttachShader dq 0
opengl_glLinkProgram dq 0
opengl_glGetProgramiv dq 0
opengl_glUseProgram dq 0
opengl_glDeleteProgram dq 0
opengl_glGetUniformLocation dq 0
opengl_glUniform1f dq 0
opengl_glUniform2f dq 0
opengl_glGenVertexArrays dq 0
opengl_glBindVertexArray dq 0
opengl_glDeleteVertexArrays dq 0
opengl_glDrawArrays dq 0
}

// On Linux a dll function is called with: call glClear    So we need labels that jump to the address.
asm procedures {
glViewport: jmp qword [opengl_glViewport]
glClearColor: jmp qword [opengl_glClearColor]
glClear: jmp qword [opengl_glClear]
glCreateShader: jmp qword [opengl_glCreateShader]
glShaderSource: jmp qword [opengl_glShaderSource]
glCompileShader: jmp qword [opengl_glCompileShader]
glGetShaderiv: jmp qword [opengl_glGetShaderiv]
glGetShaderInfoLog: jmp qword [opengl_glGetShaderInfoLog]
glDeleteShader: jmp qword [opengl_glDeleteShader]
glCreateProgram: jmp qword [opengl_glCreateProgram]
glAttachShader: jmp qword [opengl_glAttachShader]
glLinkProgram: jmp qword [opengl_glLinkProgram]
glGetProgramiv: jmp qword [opengl_glGetProgramiv]
glUseProgram: jmp qword [opengl_glUseProgram]
glDeleteProgram: jmp qword [opengl_glDeleteProgram]
glGetUniformLocation: jmp qword [opengl_glGetUniformLocation]
glUniform1f: jmp qword [opengl_glUniform1f]
glUniform2f: jmp qword [opengl_glUniform2f]
glGenVertexArrays: jmp qword [opengl_glGenVertexArrays]
glBindVertexArray: jmp qword [opengl_glBindVertexArray]
glDeleteVertexArrays: jmp qword [opengl_glDeleteVertexArrays]
glDrawArrays: jmp qword [opengl_glDrawArrays]
}

function LoadOpenGL() {
	g.[opengl_glViewport] = sdl3.SDL_GL_GetProcAddress("glViewport");
	g.[opengl_glClearColor] = sdl3.SDL_GL_GetProcAddress("glClearColor");
	g.[opengl_glClear] = sdl3.SDL_GL_GetProcAddress("glClear");
	g.[opengl_glCreateShader] = sdl3.SDL_GL_GetProcAddress("glCreateShader");
	g.[opengl_glShaderSource] = sdl3.SDL_GL_GetProcAddress("glShaderSource");
	g.[opengl_glCompileShader] = sdl3.SDL_GL_GetProcAddress("glCompileShader");
	g.[opengl_glGetShaderiv] = sdl3.SDL_GL_GetProcAddress("glGetShaderiv");
	g.[opengl_glGetShaderInfoLog] = sdl3.SDL_GL_GetProcAddress("glGetShaderInfoLog");
	g.[opengl_glDeleteShader] = sdl3.SDL_GL_GetProcAddress("glDeleteShader");
	g.[opengl_glCreateProgram] = sdl3.SDL_GL_GetProcAddress("glCreateProgram");
	g.[opengl_glAttachShader] = sdl3.SDL_GL_GetProcAddress("glAttachShader");
	g.[opengl_glLinkProgram] = sdl3.SDL_GL_GetProcAddress("glLinkProgram");
	g.[opengl_glGetProgramiv] = sdl3.SDL_GL_GetProcAddress("glGetProgramiv");
	g.[opengl_glUseProgram] = sdl3.SDL_GL_GetProcAddress("glUseProgram");
	g.[opengl_glDeleteProgram] = sdl3.SDL_GL_GetProcAddress("glDeleteProgram");
	g.[opengl_glGetUniformLocation] = sdl3.SDL_GL_GetProcAddress("glGetUniformLocation");
	g.[opengl_glUniform1f] = sdl3.SDL_GL_GetProcAddress("glUniform1f");
	g.[opengl_glUniform2f] = sdl3.SDL_GL_GetProcAddress("glUniform2f");
	g.[opengl_glGenVertexArrays] = sdl3.SDL_GL_GetProcAddress("glGenVertexArrays");
	g.[opengl_glBindVertexArray] = sdl3.SDL_GL_GetProcAddress("glBindVertexArray");
	g.[opengl_glDeleteVertexArrays] = sdl3.SDL_GL_GetProcAddress("glDeleteVertexArrays");
	g.[opengl_glDrawArrays] = sdl3.SDL_GL_GetProcAddress("glDrawArrays");
}

byte[1024] openglInfoLog = [] asm;

function CompileShader(u32 shaderType, ptr sourceCode) : u32 {
	ptr source = sourceCode;
	i32 status = 0;
	u32 shader = opengl.glCreateShader(shaderType);
	opengl.glShaderSource(shader, 1, &source, null);
	opengl.glCompileShader(shader);
	opengl.glGetShaderiv(shader, GL_COMPILE_STATUS, &status);
	if (status == 0) {
		opengl.glGetShaderInfoLog(shader, 1024, null, openglInfoLog);
		sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Shader error", openglInfoLog, null);
	}
	return shader;
}

// The result is 0 when the shaders contain an error.
function LoadShaderProgram(ptr vertexCode, ptr fragmentCode) : u32 {
	i32 status = 0;
	u32 vertexShader = CompileShader(GL_VERTEX_SHADER, vertexCode);
	u32 fragmentShader = CompileShader(GL_FRAGMENT_SHADER, fragmentCode);
	u32 program = opengl.glCreateProgram();
	opengl.glAttachShader(program, vertexShader);
	opengl.glAttachShader(program, fragmentShader);
	opengl.glLinkProgram(program);
	opengl.glDeleteShader(vertexShader);
	opengl.glDeleteShader(fragmentShader);
	opengl.glGetProgramiv(program, GL_LINK_STATUS, &status);
	if (status == 0) {
		opengl.glDeleteProgram(program);
		program = 0;
	}
	return program;
}
