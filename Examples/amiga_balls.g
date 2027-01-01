
#template sdl3

#include graphics_defines1280x720.g
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library glm libcglm-0.dll cglm

#linux   #include clib.g
#linux   #dllalias cruntime clib
#windows #library msvcrt msvcrt.dll
#windows #dllalias cruntime msvcrt


u32[SCREEN_WIDTH, SCREEN_HEIGHT] pixels = null;
bool StatusRunning = true;
int frameCount = 0;
byte[SDL3_EVENT_SIZE] event = [];
u32* eventType = &event[SDL3_EVENT_TYPE_OFFSET];
u32* eventScancode = &event[SDL3_EVENT_SCANCODE_OFFSET];
int screenpitch = SCREEN_LINESIZE;
f32[4] ballSrcRectVoetbal = [0,0,32,32];
f32[4] ballSrcRectTennisbal = [0,32,32,32];
f32[4] ballSrcRectKogel = [0,64,32,32];
f32[4] ballDestRect = [0,0,32,32];
ptr ballSrc = ballSrcRectKogel;  //ballSrcRectVoetbal;


sdl3.SDL_Init(g.SDL_INIT_VIDEO);
ptr window = sdl3.SDL_CreateWindow("Amiga balls", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, SCREEN_WIDTH, SCREEN_HEIGHT);
sdl3.SDL_SetTextureScaleMode(texture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_SetRenderVSync(renderer, 1);

#define SCREENFONT256FILEPATH "image/charset_protracker_16x16.png"
#include screen.g

ptr ballSurface = sdl3_image.IMG_Load("image/3balls_32.png");
if (ballSurface == null) return;
ptr ballTexture = sdl3.SDL_CreateTextureFromSurface(renderer, ballSurface);
if (ballTexture == null) return;
sdl3.SDL_SetTextureScaleMode(ballTexture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_DestroySurface(ballSurface);


// Following 2 functions are also in utils.g
function DegreeToRadians(float angle_deg) : float {
	return angle_deg * MATH_PI / 180.0;
}
function ValidRadian_f32(f32 radian) : f32 {
	f32 valid = radian;
	while (valid >= MATH_2PI)
		valid = valid - MATH_2PI;
	f32 floorValue = 0.0;
	while (valid < floorValue)
		valid = valid + MATH_2PI;
	return valid;
}

#define CUBE_SIZE 24

f32[] cube = [ -0.5,-0.5,-0.5,1.0,  0.5,-0.5,-0.5,1.0,
			    0.5, 0.5,-0.5,1.0,  -0.5,0.5,-0.5,1.0,
               -0.5,-0.5, 0.5,1.0,  0.5,-0.5, 0.5,1.0,
                0.5, 0.5, 0.5,1.0, -0.5, 0.5, 0.5,1.0,

			   -0.4,-0.4,-0.4,1.0,  0.4,-0.4,-0.4,1.0,
			    0.4, 0.4,-0.4,1.0, -0.4, 0.4,-0.4,1.0,
               -0.4,-0.4, 0.4,1.0,  0.4,-0.4, 0.4,1.0,
                0.4, 0.4, 0.4,1.0, -0.4, 0.4, 0.4,1.0,

			   -0.2,-0.2,-0.2,1.0,  0.2,-0.2,-0.2,1.0,
			    0.2, 0.2,-0.2,1.0, -0.2, 0.2,-0.2,1.0,
               -0.2,-0.2, 0.2,1.0,  0.2,-0.2, 0.2,1.0,
                0.2, 0.2, 0.2,1.0, -0.2, 0.2, 0.2,1.0 ] asm; 


f32[CUBE_SIZE*glm_VEC3] ndcCube = [ ] asm;


f32[16] model = [ ] asm;
f32[16] view = [ ] asm;
f32[16] proj = [ ] asm;
f32[16] mvp = [ ] asm;
ptr[3] matrixArray = [ proj, view, model ];

/*
Local -> Model -> World
World -> View  -> View/Eye
View  -> Proj  -> Clip
Clip  / w      -> NDC (Normalized Device Coordinates)
NDC  -> Viewport -> Screencoordinates

final_clip_pos   = proj x view x model x local_position;   ->  Clip Space
final_ndc        = final_clip_pos / final_clip_pos.w;      ->  NDC
final_screen_pos = viewport_transform(final_ndc);          ->  Screen Space
*/


// Model
//glm.glmc_mat4_identity(model);
//f32[3] vec3_1 = [ 1.0, 0.0, 0.0 ] asm;
//f32[3] vec3_2 = [ 0.0, 1.0, 0.0 ] asm;
//glm.glmc_rotate(model, DegreeToRadians(3.0), vec3_1);
//glm.glmc_rotate(model, DegreeToRadians(3.0), vec3_2);
//glm_translate(model, (vec3){0.0f, 0.0f, -3.0f});


// View
f32[3] vec3_eye = [ 0.0, 0.0, 4.0 ] asm;
f32[3] vec3_center = [ 0.0, 0.0, 0.0 ] asm;
f32[3] vec3_up = [ 0.0, 1.0, 0.0 ] asm;
glm.glmc_mat4_identity(view);
glm.glmc_lookat(vec3_eye, vec3_center, vec3_up, view);


// Projection
glm.glmc_mat4_identity(proj);
glm.glmc_perspective(DegreeToRadians(60.0), 1280.0 / 720.0, 0.1, 100.0, proj);


// mvp matrix is the multiplication of the proj, view and model matrices.
glm.glmc_mat4_mulN(matrixArray, 3, mvp);


// Below is the Compare function for the qsort of the ndcCube.
asm procedures {
ndcCube_Compare:
; rcx = ptr to element 1 (element is vec3) , rdx = pointer to element 2
  mov   r8, gc_linux
  test  r8, r8
  jz    .argsReady
  mov   rcx, rdi
  mov   rdx, rsi
.argsReady:
  movss xmm0, dword [rcx+8]
  movss xmm1, dword [rdx+8]
  ucomiss xmm0, xmm1		; compare the two z f32's.
  jb    .exitLess
  ja    .exitGreater
  xor	eax, eax        ; eax = 0
  ret
.exitLess:
  mov	eax, -1
  ret
.exitGreater:
  mov	eax, 1
  ret
}


f32[glm_VEC4] tmpVec4 = [] asm;
f32 cube_XRotation = 0.0;
f32 cube_YRotation = 0.0;

function RenderCube() {
	
	cube_XRotation = cube_XRotation + 0.01;
	cube_XRotation = ValidRadian_f32(cube_XRotation);
	cube_YRotation = cube_YRotation + 0.02;
	cube_YRotation = ValidRadian_f32(cube_YRotation);

	glm.glmc_mat4_identity(model);
	glm.glmc_rotate_x(model, cube_XRotation, model);
	glm.glmc_rotate_y(model, cube_YRotation, model);

	glm.glmc_mat4_mulN(matrixArray, 3, mvp);

	for (i in 0 ..< CUBE_SIZE) {
		glm.glmc_mat4_mulv(mvp, &cube[i*glm_VEC4], tmpVec4);

		float ndc_x = tmpVec4[0] / tmpVec4[3];
		float ndc_y = tmpVec4[1] / tmpVec4[3];
		float ndc_z = tmpVec4[2] / tmpVec4[3];   // depth

		ndcCube[i*glm_VEC3] = ndc_x;
		ndcCube[i*glm_VEC3+1] = ndc_y;
		ndcCube[i*glm_VEC3+2] = ndc_z;
	}

	sdl3.SDL_qsort(ndcCube, CUBE_SIZE, 3*sizeof(f32), g.ndcCube_Compare);

	for (i in (CUBE_SIZE-1)..0) {
		float screen_x = (ndcCube[i*glm_VEC3] + 0.5) * 1280.0;
		float screen_y = (1.0 - (ndcCube[i*glm_VEC3+1] + 0.5)) * 720.0; // flip Y for screen space

		float ballSize = (0.99 - ndcCube[i*glm_VEC3+2]) * 1500.0;

		ballDestRect[0] = screen_x - 32.0;
		ballDestRect[1] = screen_y - 32.0;
		ballDestRect[2] = ballSize;
		ballDestRect[3] = ballSize;

		sdl3.SDL_SetRenderScale(renderer, 1.0, 1.0);
		sdl3.SDL_RenderTextureRotated(renderer, ballTexture, ballSrc, ballDestRect, 0.0, null, g.SDL_FLIP_NONE);
	}
}

gc.fill(g.[screentext_p], SCREEN_TEXTSIZE, ' ');
gc.fill(g.[screencolor_p], SCREEN_TEXTSIZE, 0xbf);
//gc.rectfill(g.[screencolor_p], 21, 45, SCREEN_TEXTCOLUMNS, 0x6e);
//gc.rectfill(g.[screencolor_p]+59, 21, 45, SCREEN_TEXTCOLUMNS, 0x6e);
//gc.fill(g.[screencolor_p]+SCREEN_TEXTCOLUMNS*22, 21, 0xe6);
//gc.fill(g.[screencolor_p]+SCREEN_TEXTCOLUMNS*22+59, 21, 0xe6);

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

	u8* keyState = sdl3.SDL_GetKeyboardState(null);
	if (keyState[g.SDL_SCANCODE_UP]) { }
	if (keyState[g.SDL_SCANCODE_LEFT]) { }
	if (keyState[g.SDL_SCANCODE_RIGHT]) { }
	if (keyState[g.SDL_SCANCODE_DOWN]) { }

	sdl3.SDL_LockTexture(texture, null, &pixels, &screenpitch);
	g.[pixels_p] = pixels;
	g.[pixels_screen_p] = pixels;

	g.[screen_cursor] = SCREEN_TEXTCOLUMNS;
	println("The 3d object is calculated using cglm.");
	println("Cglm is not available by default on Manjaro Linux.\n\n");
	println("You need to build it from source using:");
	println("--> pamac build cglm.\n\n");
	println("After that, you need to relink it to libm.");
	println("--> sudo patchelf --add-needed libm.so.6 /usr/lib/libcglm.so.0\n\n");
	println("These kind of manual actions are a problem for large scale linux acceptance.");
	println("Maybe A.I. can bridge the gap...");

	ScreenDrawTextLines();
	//GC_ClearScreenPixels(0xff000000);
	sdl3.SDL_UnlockTexture(texture);
	sdl3.SDL_RenderTexture(renderer, texture, null, null);

	RenderCube();

	sdl3.SDL_RenderPresent(renderer);
	frameCount++;
}


sdl3.SDL_DestroyTexture(ballTexture);
sdl3.SDL_DestroyTexture(texture);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
FreeScreenBuffers();

