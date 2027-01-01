
#template raylib

#include graphics_defines1280x720.g
#library raylib raylib.dll raylib
#library glm libcglm-0.dll cglm

#define TEXT_COLOR 0xffb9b9b9
#define TEXT_BACKGROUND 0xff686868
#define TEXT_FONTSIZE 20
#define TEXT_LINEHEIGHT 20

raylib.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Amiga balls");
raylib.SetTargetFPS(60);

raylib_Texture2D ballTexture = raylib.LoadTexture(GC_CurrentExeDir + "/image/3balls_32.png");
if (ballTexture.id == 0) { raylib.CloseWindow(); return; }
raylib.SetTextureFilter(ballTexture, TEXTURE_FILTER_POINT);
raylib.SetTextureWrap(ballTexture, TEXTURE_WRAP_CLAMP);

raylib_Rectangle ballSrcRectVoetbal = raylib_Rectangle(0.0f, 0.0f, 32.0f, 32.0f);
raylib_Rectangle ballSrcRectTennisbal = raylib_Rectangle(0.0f, 32.0f, 32.0f, 32.0f);
raylib_Rectangle ballSrcRectKogel = raylib_Rectangle(0.0f, 64.0f, 32.0f, 32.0f);
raylib_Rectangle ballDestRect = raylib_Rectangle(0.0f, 0.0f, 32.0f, 32.0f);
raylib_Vector2 ballOrigin = raylib_Vector2(0.0f, 0.0f);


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


// Sort the ndcCube on depth (z), the nearest point first. Each element is a vec3.
function SortNdcCube() {
	for (int i = 1; i < CUBE_SIZE; i++) {
		f32 x = ndcCube[i*glm_VEC3];
		f32 y = ndcCube[i*glm_VEC3+1];
		f32 z = ndcCube[i*glm_VEC3+2];
		int j = i - 1;
		while (j >= 0) {
			if (ndcCube[j*glm_VEC3+2] <= z)
				break;
			ndcCube[(j+1)*glm_VEC3] = ndcCube[j*glm_VEC3];
			ndcCube[(j+1)*glm_VEC3+1] = ndcCube[j*glm_VEC3+1];
			ndcCube[(j+1)*glm_VEC3+2] = ndcCube[j*glm_VEC3+2];
			j--;
		}
		ndcCube[(j+1)*glm_VEC3] = x;
		ndcCube[(j+1)*glm_VEC3+1] = y;
		ndcCube[(j+1)*glm_VEC3+2] = z;
	}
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

	SortNdcCube();

	// Draw the farthest ball first.
	for (i in (CUBE_SIZE-1)..0) {
		float screen_x = (ndcCube[i*glm_VEC3] + 0.5) * 1280.0;
		float screen_y = (1.0 - (ndcCube[i*glm_VEC3+1] + 0.5)) * 720.0; // flip Y for screen space

		float ballSize = (0.99 - ndcCube[i*glm_VEC3+2]) * 1500.0;

		ballDestRect.x = screen_x - 32.0;
		ballDestRect.y = screen_y - 32.0;
		ballDestRect.width = ballSize;
		ballDestRect.height = ballSize;

		// Use ballSrcRectVoetbal or ballSrcRectTennisbal for another ball.
		raylib.DrawTexturePro(ballTexture, ballSrcRectKogel, ballDestRect, ballOrigin, 0.0f, COLOR_WHITE);
	}
}

function writeLine(int row, string text) {
	raylib.DrawText(text, 4, row * TEXT_LINEHEIGHT, TEXT_FONTSIZE, TEXT_COLOR);
}

while (!raylib.WindowShouldClose())    // window closed or Escape pressed
{
	raylib.BeginDrawing();
	raylib.ClearBackground(TEXT_BACKGROUND);

	writeLine(1, "The 3d object is calculated using cglm.");
	writeLine(2, "Cglm is not available by default on Manjaro Linux.");
	writeLine(5, "You need to build it from source using:");
	writeLine(6, "--> pamac build cglm.");
	writeLine(9, "After that, you need to relink it to libm.");
	writeLine(10, "--> sudo patchelf --add-needed libm.so.6 /usr/lib/libcglm.so.0");
	writeLine(13, "These kind of manual actions are a problem for large scale linux acceptance.");
	writeLine(14, "Maybe A.I. can bridge the gap...");

	RenderCube();

	raylib.EndDrawing();
}

raylib.UnloadTexture(ballTexture);
raylib.CloseWindow();
