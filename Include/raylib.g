
#define COLOR_BLANK 0x00000000
#define COLOR_BLACK 0xff000000
#define COLOR_WHITE 0xffffffff
#define COLOR_RAYWHITE 0xfff5f5f5
#define COLOR_LIGHTGRAY 0xffc8c8c8
#define COLOR_GREEN 0xff30e400
#define COLOR_RED 0xff3729e6
#define SHADER_UNIFORM_FLOAT 0
#define SHADER_UNIFORM_VEC2 1
#define SHADER_UNIFORM_VEC3 2
#define SHADER_UNIFORM_VEC4 3
#define SHADER_UNIFORM_INT 4
#define SHADER_UNIFORM_IVEC2 5
#define SHADER_UNIFORM_IVEC3 6
#define SHADER_UNIFORM_IVEC4 7
#define SHADER_UNIFORM_SAMPLER2D 8

#define CONFIG_FLAG_VSYNC_HINT          0x00000040    // Set to try enabling V-Sync on GPU
#define CONFIG_FLAG_FULLSCREEN_MODE     0x00000002    // Set to run program in fullscreen
#define CONFIG_FLAG_WINDOW_RESIZABLE    0x00000004    // Set to allow resizable window
#define CONFIG_FLAG_WINDOW_UNDECORATED  0x00000008    // Set to disable window decoration (frame and buttons)
#define CONFIG_FLAG_WINDOW_HIDDEN       0x00000080    // Set to hide window
#define CONFIG_FLAG_WINDOW_MINIMIZED    0x00000200    // Set to minimize window (iconify)
#define CONFIG_FLAG_WINDOW_MAXIMIZED    0x00000400    // Set to maximize window (expanded to monitor)
#define CONFIG_FLAG_WINDOW_UNFOCUSED    0x00000800    // Set to window non focused
#define CONFIG_FLAG_WINDOW_TOPMOST      0x00001000    // Set to window always on top
#define CONFIG_FLAG_WINDOW_ALWAYS_RUN   0x00000100    // Set to allow windows running while minimized
#define CONFIG_FLAG_WINDOW_TRANSPARENT  0x00000010    // Set to allow transparent framebuffer
#define CONFIG_FLAG_WINDOW_HIGHDPI      0x00002000    // Set to support HighDPI
#define CONFIG_FLAG_WINDOW_MOUSE_PASSTHROUGH 0x00004000  // Set to support mouse passthrough, only supported when FLAG_WINDOW_UNDECORATED
#define CONFIG_FLAG_BORDERLESS_WINDOWED_MODE 0x00008000  // Set to run program in borderless windowed mode
#define CONFIG_FLAG_MSAA_4X_HINT        0x00000020    // Set to try enabling MSAA 4X
#define CONFIG_FLAG_INTERLACED_HINT     0x00010000    // Set to try enabling interlaced video format (for V3D)

#define PIXELFORMAT_UNCOMPRESSED_GRAYSCALE     1  // 8 bit per pixel (no alpha)
#define PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA    2  // 8*2 bpp (2 channels)
#define PIXELFORMAT_UNCOMPRESSED_R5G6B5        3  // 16 bpp
#define PIXELFORMAT_UNCOMPRESSED_R8G8B8        4  // 24 bpp
#define PIXELFORMAT_UNCOMPRESSED_R5G5B5A1      5  // 16 bpp (1 bit alpha)
#define PIXELFORMAT_UNCOMPRESSED_R4G4B4A4      6  // 16 bpp (4 bit alpha)
#define PIXELFORMAT_UNCOMPRESSED_R8G8B8A8      7  // 32 bpp
#define PIXELFORMAT_UNCOMPRESSED_R32           8  // 32 bpp (1 channel - float)
#define PIXELFORMAT_UNCOMPRESSED_R32G32B32     9  // 32*3 bpp (3 channels - float)
#define PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 10  // 32*4 bpp (4 channels - float)
#define PIXELFORMAT_UNCOMPRESSED_R16          11  // 16 bpp (1 channel - half float)
#define PIXELFORMAT_UNCOMPRESSED_R16G16B16    12  // 16*3 bpp (3 channels - half float)
#define PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 13  // 16*4 bpp (4 channels - half float)
#define PIXELFORMAT_COMPRESSED_DXT1_RGB       14  // 4 bpp (no alpha)
#define PIXELFORMAT_COMPRESSED_DXT1_RGBA      15  // 4 bpp (1 bit alpha)
#define PIXELFORMAT_COMPRESSED_DXT3_RGBA      16  // 8 bpp
#define PIXELFORMAT_COMPRESSED_DXT5_RGBA      17  // 8 bpp
#define PIXELFORMAT_COMPRESSED_ETC1_RGB       18  // 4 bpp
#define PIXELFORMAT_COMPRESSED_ETC2_RGB       19  // 4 bpp
#define PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA  20  // 8 bpp
#define PIXELFORMAT_COMPRESSED_PVRT_RGB       21  // 4 bpp
#define PIXELFORMAT_COMPRESSED_PVRT_RGBA      22  // 4 bpp
#define PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA  23  // 8 bpp
#define PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA  24  // 2 bpp

#define TEXTURE_FILTER_POINT     0  // No filter, just pixel approximation
#define TEXTURE_FILTER_BILINEAR  1  // Linear filtering
#define TEXTURE_WRAP_REPEAT      0  // Repeats texture in tiled mode
#define TEXTURE_WRAP_CLAMP       1  // Clamps texture to edge pixel in tiled mode

#define KEY_RIGHT 262
#define KEY_LEFT  263
#define KEY_DOWN  264
#define KEY_UP    265

#define MOUSE_BUTTON_LEFT   0
#define MOUSE_BUTTON_RIGHT  1
#define MOUSE_BUTTON_MIDDLE 2

#define CAMERA_PERSPECTIVE   0
#define CAMERA_ORTHOGRAPHIC  1

#define CAMERA_CUSTOM        0  // UpdateCamera() does nothing
#define CAMERA_FREE          1
#define CAMERA_ORBITAL       2
#define CAMERA_FIRST_PERSON  3
#define CAMERA_THIRD_PERSON  4

#define MATERIAL_MAP_DIFFUSE 0  // Same as MATERIAL_MAP_ALBEDO


class raylib_Vector2 struct {
	f32 x;
	f32 y;
}


class raylib_Vector3 struct {
	f32 x;
	f32 y;
	f32 z;
}


class raylib_Camera3D {
    f32 position_x;         // Camera position
    f32 position_y;
    f32 position_z;
    f32 target_x;           // Camera target it looks-at
    f32 target_y;
    f32 target_z;
    f32 up_x;               // Camera up vector (rotation over its axis)
    f32 up_y;
    f32 up_z;
    f32 fovy;               // Camera field-of-view aperture in Y (degrees) in perspective
    i32 projection;         // CAMERA_PERSPECTIVE or CAMERA_ORTHOGRAPHIC
}


// Layout of raylib 6.x
class raylib_Mesh {
    i32 vertexCount;        // Number of vertices stored in arrays
    i32 triangleCount;      // Number of triangles stored (indexed or not)
    ptr vertices;           // Vertex position (XYZ - 3 components per vertex)
    ptr texcoords;          // Vertex texture coordinates (UV - 2 components per vertex)
    ptr texcoords2;         // Vertex texture second coordinates
    ptr normals;            // Vertex normals (XYZ - 3 components per vertex)
    ptr tangents;           // Vertex tangents (XYZW - 4 components per vertex)
    ptr colors;             // Vertex colors (RGBA - 4 components per vertex)
    ptr indices;            // Vertex indices (in case vertex data comes indexed)
    i32 boneCount;          // Number of bones
    ptr boneIndices;        // Vertex bone indices
    ptr boneWeights;        // Vertex bone weight
    ptr animVertices;       // Animated vertex positions
    ptr animNormals;        // Animated normals
    u32 vaoId;              // OpenGL Vertex Array Object id
    ptr vboId;              // OpenGL Vertex Buffer Objects id
}


// Layout of raylib 6.x
class raylib_Model {
    f32[16] transform;      // Local transform matrix
    i32 meshCount;          // Number of meshes
    i32 materialCount;      // Number of materials
    ptr meshes;             // Meshes array
    ptr materials;          // Materials array
    ptr meshMaterial;       // Mesh material number
    i32 skeleton_boneCount; // Number of bones
    ptr skeleton_bones;     // Bones information
    ptr skeleton_bindPose;  // Bones base transformation
    ptr currentPose;        // Current animation pose
    ptr boneMatrices;       // Bones animated transformation matrices
}


class raylib_Shader struct {
    u32 id;         // Shader program id
    int* locs;      // Shader locations array (RL_MAX_SHADER_LOCATIONS)
}


class raylib_Texture2D {
    u32 id;                 // OpenGL texture id
    i32 width;              // Texture base width
    i32 height;             // Texture base height
    i32 mipmaps;            // Mipmap levels, 1 by default
    i32 format;             // Data format (PixelFormat type)
}


class raylib_RenderTexture {
    u32 id;                       // OpenGL framebuffer object id
    u32 texture_id;               // OpenGL texture id
    i32 texture_width;            // Texture base width
    i32 texture_height;           // Texture base height
    i32 texture_mipmaps;          // Mipmap levels, 1 by default
    i32 texture_format;           // Data format (PixelFormat type)
    u32 depth_id;                 // OpenGL texture id
    i32 depth_width;              // Texture base width
    i32 depth_height;             // Texture base height
    i32 depth_mipmaps;            // Mipmap levels, 1 by default
    i32 depth_format;             // Data format (PixelFormat type)
}


class raylib_Color struct {
    u8 r;        // Color red value
    u8 g;        // Color green value
    u8 b;        // Color blue value
    u8 a;        // Color alpha value
}


class raylib_Image {
    ptr data;               // Image raw data
    i32 width;              // Image base width
    i32 height;             // Image base height
    i32 mipmaps;            // Mipmap levels, 1 by default
    i32 format;             // Data format (PixelFormat type)
}


class raylib_Rectangle struct {
    f32 x;                // Rectangle top-left corner position x
    f32 y;                // Rectangle top-left corner position y
    f32 width;            // Rectangle width
    f32 height;           // Rectangle height
}


class raylib_Wave {
    u32 frameCount;    // Total number of frames (considering channels)
    u32 sampleRate;    // Frequency (samples per second)
    u32 sampleSize;    // Bit depth (bits per sample): 8, 16, 32 (24 not supported)
    u32 channels;      // Number of channels (1-mono, 2-stereo, ...)
    ptr data;          // Buffer data pointer
}


class raylib_Sound {
    ptr buffer;       // Pointer to internal data used by the audio system
    ptr processor;    // Pointer to internal data processor, useful for audio effects

    u32 sampleRate;    // Frequency (samples per second)
    u32 sampleSize;    // Bit depth (bits per sample): 8, 16, 32 (24 not supported)
    u32 channels;      // Number of channels (1-mono, 2-stereo, ...)
    u32 __opvul1;

    u32 frameCount;    // Total number of frames (considering channels)
    u32 __opvul2;
}


class raylib_Music {
    ptr buffer;       // Pointer to internal data used by the audio system
    ptr processor;    // Pointer to internal data processor, useful for audio effects

    u32 sampleRate;    // Frequency (samples per second)
    u32 sampleSize;    // Bit depth (bits per sample): 8, 16, 32 (24 not supported)
    u32 channels;      // Number of channels (1-mono, 2-stereo, ...)
    u32 __opvul1;

    u32 frameCount;    // Total number of frames (considering channels)
    u8 looping;        // Music looping enable
    u8 __opvul2;
    u8 __opvul3;
    u8 __opvul4;

    i32 ctxType;       // Type of music context (audio filetype)
    u32 __opvul5;
    ptr ctxData;       // Audio context data, depends on type
}

dll raylib function InitWindow(int width, int height, string title);
dll raylib function CloseWindow();
dll raylib function WindowShouldClose() : boolean;
dll raylib function BeginDrawing();
dll raylib function EndDrawing();
dll raylib function ClearBackground(u32 color);
dll raylib function DrawText(string text, int posX, int posY, int fontSize, u32 color);
dll raylib function MeasureText(string text, int fontSize) : i32;
dll raylib function DrawCircleV(raylib_Vector2 center, f32 radius, u32 color);
dll raylib function LoadFileData(string fileName, ptr dataSize) : ptr;
dll raylib function UnloadFileData(ptr data);
dll raylib function LoadMusicStreamFromMemory(string fileType, ptr data, int dataSize) : raylib_Music;
dll raylib function LoadImage(string fileName) : raylib_Image;
dll raylib function UnloadImage(raylib_Image image);
dll raylib function LoadImageColors(raylib_Image image) : ptr;
dll raylib function UnloadImageColors(ptr colors);
dll raylib function IsKeyReleased(int key) : bool;

// Timing-related functions
dll raylib function SetTargetFPS(int fps);  // Set target FPS (maximum)
dll raylib function GetFrameTime() : f32;   // Get time in seconds for last frame drawn (delta time)
dll raylib function GetTime() : float;      // Get elapsed time in seconds since InitWindow()
dll raylib function GetFPS() : i32;         // Get current FPS

dll raylib function LoadShaderFromMemory(string vsCode, string fsCode) : raylib_Shader;
dll raylib function GetShaderLocation(raylib_Shader shader, string uniformName) : i32;
dll raylib function SetShaderValue(raylib_Shader shader, int locIndex, ptr value, int uniformType);
dll raylib function SetShaderValueV(raylib_Shader shader, int locIndex, ptr value, int uniformType, int count);
dll raylib function SetShaderValueTexture(raylib_Shader shader, int locIndex, raylib_Texture2D texture);
dll raylib function BeginShaderMode(raylib_Shader shader);
dll raylib function EndShaderMode();
dll raylib function DrawRectangle(int posX, int posY, int width, int height, u32 color);
dll raylib function DrawTriangle(raylib_Vector2 v1, raylib_Vector2 v2, raylib_Vector2 v3, u32 color);
dll raylib function UnloadShader(raylib_Shader shader);
dll raylib function IsShaderValid(raylib_Shader shader) : bool;

dll raylib function rlGetVersion() : i32;
dll raylib function LoadTexture(string fileName) : raylib_Texture2D;
dll raylib function UnloadTexture(raylib_Texture2D texture2d);
dll raylib function DrawTexture(raylib_Texture2D texture2d, int posX, int posY, u32 tint);
dll raylib function DrawTexturePro(raylib_Texture2D texture2d, raylib_Rectangle source, raylib_Rectangle dest, raylib_Vector2 origin, f32 rotation, u32 tint);
dll raylib function DrawTextureRec(raylib_Texture2D texture2d, raylib_Rectangle source, raylib_Vector2 position, u32 tint);
dll raylib function GetMousePosition() : raylib_Vector2;
dll raylib function IsMouseButtonDown(int button) : bool;
dll raylib function IsMouseButtonPressed(int button) : bool;
dll raylib function IsMouseButtonReleased(int button) : bool;

dll raylib function GetCurrentMonitor() : i32;
dll raylib function GetMonitorWidth(int monitor) : i32;
dll raylib function GetMonitorHeight(int monitor) : i32;
dll raylib function SetConfigFlags(u64 flags);

dll raylib function GetScreenWidth() : i32;
dll raylib function GetScreenHeight() : i32;

dll raylib function SetWindowState(u64 flags);
dll raylib function SetWindowSize(int width, int height);
dll raylib function IsWindowFullscreen() : bool;

dll raylib function ShowCursor();
dll raylib function HideCursor();
dll raylib function IsCursorHidden() : bool;
dll raylib function IsWindowReady() : bool;

dll raylib function ToggleFullscreen();
dll raylib function UpdateTexture(raylib_Texture2D texture, ptr pixels);
dll raylib function SetTextureFilter(raylib_Texture2D texture, int filter);
dll raylib function SetTextureWrap(raylib_Texture2D texture, int wrap);
dll raylib function LoadTextureFromImage(raylib_Image image) : raylib_Texture2D;
dll raylib function GenImageGradientRadial(int width, int height, f32 density, u32 inner, u32 outer) : raylib_Image;
dll raylib function LoadRenderTexture(int width, int height) : raylib_RenderTexture;

dll raylib function BeginTextureMode(raylib_RenderTexture target);
dll raylib function EndTextureMode();
dll raylib function GetRandomValue(i32 min, i32 max) : u32;
dll raylib function ColorFromHSV(f32 hue, f32 saturation, f32 value) : u32;

dll raylib function GetKeyPressed() : u32;
dll raylib function GetCharPressed() : u32;
dll raylib function IsKeyDown(int key) : bool;
dll raylib function IsKeyPressed(int key) : bool;
dll raylib function IsKeyPressedRepeat(int key) : bool;

dll raylib function DrawFPS(int posX, int posY);
dll raylib function ClearWindowState(u32 flags);

dll raylib function LoadWave(string fileName) : raylib_Wave;
dll raylib function LoadSoundFromWave(raylib_Wave wave) : raylib_Sound;
dll raylib function UnloadWave(raylib_Wave wave);
dll raylib function UnloadSound(raylib_Sound sound);
dll raylib function PlaySound(raylib_Sound sound);
dll raylib function IsSoundPlaying(raylib_Sound sound) : bool;
dll raylib function InitAudioDevice();
dll raylib function CloseAudioDevice();
dll raylib function SetMasterVolume(f32 volume);
dll raylib function SetSoundVolume(raylib_Sound sound, f32 volume);

dll raylib function LoadMusicStream(string fileName) : raylib_Music;
dll raylib function PlayMusicStream(raylib_Music music);
dll raylib function UnloadMusicStream(raylib_Music music);
dll raylib function IsMusicStreamPlaying(raylib_Music music) : bool;
dll raylib function UpdateMusicStream(raylib_Music music);
dll raylib function StopMusicStream(raylib_Music music);

dll raylib function TraceLog(int logLevel, string text);

// The low-level functions of raylib (rlgl) can draw triangles with a texture.
dll raylib function rlBegin(int mode);
dll raylib function rlEnd();
dll raylib function rlSetTexture(u32 id);
dll raylib function rlColor4ub(int r, int g, int b, int a);
dll raylib function rlTexCoord2f(f32 x, f32 y);
dll raylib function rlVertex2f(f32 x, f32 y);
dll raylib function rlVertex3f(f32 x, f32 y, f32 z);

// 3D camera, meshes and models
dll raylib function DisableCursor();   // Hides the cursor and locks it in the window
dll raylib function EnableCursor();
dll raylib function BeginMode3D(raylib_Camera3D camera);
dll raylib function EndMode3D();
dll raylib function UpdateCamera(ptr camera, int mode);
dll raylib function GenMeshCubicmap(raylib_Image cubicmap, raylib_Vector3 cubeSize) : raylib_Mesh;
dll raylib function LoadModelFromMesh(raylib_Mesh mesh) : raylib_Model;
dll raylib function UnloadModel(raylib_Model model);
dll raylib function DrawModel(raylib_Model model, raylib_Vector3 position, f32 scale, u32 tint);
dll raylib function SetMaterialTexture(ptr material, int mapType, raylib_Texture2D texture);
dll raylib function DrawTextureEx(raylib_Texture2D texture, raylib_Vector2 position, f32 rotation, f32 scale, u32 tint);
dll raylib function DrawRectangleLines(int posX, int posY, int width, int height, u32 color);
dll raylib function CheckCollisionCircleRec(raylib_Vector2 center, f32 radius, raylib_Rectangle rec) : bool;
