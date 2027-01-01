

//int tmp = sdl3.SDL_rand_r(&RandomSeed, 100);


#define SDL3_EVENT_SIZE 128
#define SDL3_EVENT_TYPE_OFFSET 0
#define SDL3_EVENT_SCANCODE_OFFSET 24

#define SDL3_KEYBOARDEVENT_TYPE_U32 0
#define SDL3_KEYBOARDEVENT_RESERVED_U32 4
#define SDL3_KEYBOARDEVENT_TIMESTAMP_U64 8
#define SDL3_KEYBOARDEVENT_WINDOWID_U32 16
#define SDL3_KEYBOARDEVENT_WHICH_U32 20
#define SDL3_KEYBOARDEVENT_SCANCODE_U32 24
#define SDL3_KEYBOARDEVENT_KEYCODE_U32 28
#define SDL3_KEYBOARDEVENT_KEYMOD_U16 32
#define SDL3_KEYBOARDEVENT_RAW_U16 34
#define SDL3_KEYBOARDEVENT_DOWN_U8 36
#define SDL3_KEYBOARDEVENT_REPEAT_U8 37

#define SDL_BLENDMODE_NONE 0x00000000
#define SDL_BLENDMODE_BLEND 0x00000001
#define SDL_BLENDMODE_BLEND_PREMULTIPLIED 0x00000010
#define SDL_BLENDMODE_ADD 0x00000002
#define SDL_BLENDMODE_ADD_PREMULTIPLIED 0x00000020
#define SDL_BLENDMODE_MOD 0x00000004
#define SDL_BLENDMODE_MUL 0x00000008
#define SDL_BLENDMODE_INVALID 0x7FFFFFFF

#define SDL_EVENT_WINDOW_SHOWN 0x202

dll sdl3 function SDL_Init(int flags);
dll sdl3 function SDL_SetHint(string hint, string value);
dll sdl3 function SDL_GetRenderDriver(int index) : string;
dll sdl3 function SDL_CreateWindow(string title, int w, int h, int flags);
dll sdl3 function SDL_CreateRenderer(ptr window, string name);
dll sdl3 function SDL_CreateTexture(ptr renderer, int format, int access, int w, int h);
dll sdl3 function SDL_SetRenderVSync(ptr renderer, int vsync);
dll sdl3 function SDL_PollEvent(ptr event) : bool;
dll sdl3 function SDL_LockTexture(ptr texture, ptr rect, ptr pixels, ptr pitch);
dll sdl3 function SDL_UnlockTexture(ptr texture);
dll sdl3 function SDL_GetTicks() : u64;
dll sdl3 function SDL_RenderTexture(ptr renderer, ptr texture, ptr srcrect, ptr dstrect);
dll sdl3 function SDL_RenderTextureRotated(ptr renderer, ptr texture, ptr srcrect, ptr dstrect, float angle, ptr center, int flip);
dll sdl3 function SDL_RenderPresent(ptr renderer);
dll sdl3 function SDL_DestroyTexture(ptr texture);
dll sdl3 function SDL_DestroyRenderer(ptr renderer);
dll sdl3 function SDL_DestroyWindow(ptr window);
dll sdl3 function SDL_Quit();
dll sdl3 function SDL_CreateTextureFromSurface(ptr renderer, ptr surface);
dll sdl3 function SDL_DestroySurface(ptr surface);
dll sdl3 function SDL_ShowCursor();
dll sdl3 function SDL_HideCursor();
dll sdl3 function SDL_RenderDebugText(ptr renderer, f32 x, f32 y, string str);
dll sdl3 function SDL_SetRenderDrawColor(ptr renderer, int r, int g, int b, int a);
dll sdl3 function SDL_RenderClear(ptr renderer);
dll sdl3 function SDL_SetRenderScale(ptr renderer, f32 scaleX, f32 scaleY);
dll sdl3 function SDL_LoadWAV(ptr path, ptr audiospec, ptr audio_buf, u32* audio_len) : bool;
dll sdl3 function SDL_OpenAudioDeviceStream(int devid, ptr audiospec, ptr callback, ptr userdata) : ptr;
dll sdl3 function SDL_ResumeAudioStreamDevice(ptr stream) : bool;
dll sdl3 function SDL_GetAudioStreamAvailable(ptr stream) : int;
dll sdl3 function SDL_GetAudioStreamQueued(ptr stream) : i32;
dll sdl3 function SDL_PutAudioStreamData(ptr stream, ptr buf, int len) : bool;
dll sdl3 function SDL_free(ptr mem);
dll sdl3 function SDL_GetMouseState(ptr x, ptr y) : u32;  // result = mousestatemask
dll sdl3 function SDL_PumpEvents();
dll sdl3 function SDL_HasMouse();
dll sdl3 function SDL_GetKeyboardState(ptr numkeys) : ptr;
dll sdl3 function SDL_SetTextureScaleMode(ptr texture, int scalemode);
dll sdl3 function SDL_SetTextureAlphaMod(ptr texture, int alpha);
dll sdl3 function SDL_memcpy(ptr dst, ptr src, int len) : ptr;
dll sdl3 function SDL_ConvertSurface(ptr surface, int format) : ptr;
dll sdl3 function SDL_SetWindowTitle(ptr window, ptr title) : bool;

dll sdl3 function SDL_srand(int seed);
dll sdl3 function SDL_rand(i32 n) : i32;
dll sdl3 function SDL_randf() : f32;
dll sdl3 function SDL_rand_bits() : i32;
dll sdl3 function SDL_fabs(float x) : float;
dll sdl3 function SDL_abs(i32 x) : i32;
dll sdl3 function SDL_rand_r(ptr state, i32 n) : i32;
dll sdl3 function SDL_randf_r(ptr state) : f32;
dll sdl3 function SDL_rand_bits_r(ptr state) : u32;

dll sdl3 function SDL_cos(float value) : float;
dll sdl3 function SDL_sin(float value) : float;
dll sdl3 function SDL_sqrt(float value) : float;
dll sdl3 function SDL_atan2(float y, float x) : float;
dll sdl3 function SDL_cosf(f32 value) : f32;
dll sdl3 function SDL_sinf(f32 value) : f32;

dll sdl3 function SDL_RenderFillRect(ptr renderer, ptr rect);
dll sdl3 function SDL_RenderReadPixels(ptr renderer, ptr rect) : ptr;  // result = SDL_Surface*
dll sdl3 function SDL_RenderLine(ptr renderer, f32 x1, f32 y1, f32 x2, f32 y2) : bool;

dll sdl3 function SDL_qsort(ptr base, int nrElements, int sizeElement, ptr compareCallback);
dll sdl3 function SDL_LoadPNG(string filename) : ptr;  // result = SDL_Surface*

dll sdl3 function SDL_SetRenderTarget(ptr renderer, ptr texture);
dll sdl3 function SDL_SetTextureBlendMode(ptr texture, u32 blendmode);
dll sdl3 function SDL_RenderGeometry(ptr renderer, ptr texture, ptr vertices, int num_vertices, ptr indices, int num_indices);
dll sdl3 function SDL_OpenAudioDevice(u32 devid, ptr audiospec);
dll sdl3 function SDL_DestroyAudioStream(ptr stream);
dll sdl3 function SDL_ShowSimpleMessageBox(int messageBoxFlags, string title, string message, ptr sdlWindow) : bool;
dll sdl3 function SDL_CreateProperties() : i32;
dll sdl3 function SDL_SetNumberProperty(i32 props, string propname, int val) : bool;
dll sdl3 function SDL_DestroyProperties(i32 props);
dll sdl3 function SDL_GetError() : string;
dll sdl3 function SDL_SaveBMP(ptr surface, ptr path) : bool;

dll sdl3 function SDL_GL_SetAttribute(i32 attr, i32 value) : bool;
dll sdl3 function SDL_GL_CreateContext(ptr window) : ptr;
dll sdl3 function SDL_GL_DestroyContext(ptr context) : bool;
dll sdl3 function SDL_GL_GetProcAddress(string name) : ptr;
dll sdl3 function SDL_GL_SetSwapInterval(i32 interval) : bool;
dll sdl3 function SDL_GL_SwapWindow(ptr window) : bool;
dll sdl3 function SDL_GetWindowSizeInPixels(ptr window, ptr w, ptr h) : bool;


class SDL_AudioSpec packed {
	u32 format;
	i32 channels;
	i32 freq;
}


class SDL_Surface {     //sizeof: 48 bytes
    u32 flags;
    u32 pixelformat;
    i32 width;
    i32 height;
    i32 pitch;
	ptr pixels;
	i32 refcount;
	u64 reserved;
}


class SDL_Vertex {		//sizeof: 8*4=32 bytes
	f32 posX;
	f32 posY;
	f32 red;
	f32 green;
	f32 blue;
	f32 alpha;
	f32 texX;
	f32 texY;
}


class sdl3_MouseState {
	bool LeftPressed;
	bool RightPressed;
	f32 x_f32;
	f32 y_f32;
	int x;
	int y;
	bool OldLeftPressed;
	bool LeftWasClicked;
    function GetMouseState() {
		u32 mouseState = sdl3.SDL_GetMouseState(&this.x_f32, &this.y_f32);
		this.LeftPressed = mouseState & g.SDL_BUTTON_LMASK;
		this.RightPressed = mouseState & g.SDL_BUTTON_RMASK;
		this.x = this.x_f32;
		this.y = this.y_f32;
		if (this.OldLeftPressed && !this.LeftPressed)
			this.LeftWasClicked = true;
		else
			this.LeftWasClicked = false;
		this.OldLeftPressed = this.LeftPressed;
    }
}


class WavPlayer {
	u8* data;
	u32 length;
	ptr stream;
	function Load(string str, ptr spec) {
		sdl3.SDL_LoadWAV(str, spec, &this.data, &this.length);
		this.stream = sdl3.SDL_OpenAudioDeviceStream(g.SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK, spec, null, null);
	}
	function Play() {
		sdl3.SDL_ResumeAudioStreamDevice(this.stream);
		if (sdl3.SDL_GetAudioStreamAvailable(this.stream) < this.length) {
			sdl3.SDL_PutAudioStreamData(this.stream, this.data, this.length);
		}
	}
	function Free() {
		sdl3.SDL_DestroyAudioStream(this.stream);
		sdl3.SDL_free(this.data);
	}
}

function SimpleMessage(string message) {
	sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Message", message, null);
}



asm equates {
SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK equ 0xFFFFFFFF
SDL_AUDIO_DEVICE_DEFAULT_RECORDING equ 0xFFFFFFFE

SDL_INIT_AUDIO		equ 0x00000010
SDL_INIT_VIDEO		equ 0x00000020
SDL_INIT_JOYSTICK	equ 0x00000200
SDL_INIT_HAPTIC 	equ 0x00001000
SDL_INIT_GAMEPAD    equ 0x00002000
SDL_INIT_EVENTS 	equ 0x00004000
SDL_INIT_SENSOR 	equ 0x00008000
SDL_INIT_CAMERA 	equ 0x00010000

SDL_BUTTON_LMASK equ 1
SDL_BUTTON_MMASK equ 2
SDL_BUTTON_RMASK equ 4
SDL_BUTTON_X1MASK equ 8
SDL_BUTTON_X2MASK equ 16

; The flags on a window

SDL_WINDOW_FULLSCREEN	      equ 0x00000001	; fullscreen window
SDL_WINDOW_OPENGL	          equ 0x00000002	; window usable with OpenGL context
SDL_WINDOW_OCCLUDED	          equ 0x00000004
SDL_WINDOW_HIDDEN	          equ 0x00000008	; window is not visible
SDL_WINDOW_BORDERLESS	      equ 0x00000010	; no window decoration
SDL_WINDOW_RESIZABLE	      equ 0x00000020	; window can be resized
SDL_WINDOW_MINIMIZED	      equ 0x00000040	; window is minimized
SDL_WINDOW_MAXIMIZED	      equ 0x00000080	; window is maximized
SDL_WINDOW_INPUT_GRABBED      equ 0x00000100	; window has grabbed input focus
SDL_WINDOW_INPUT_FOCUS	      equ 0x00000200	; window has input focus
SDL_WINDOW_MOUSE_FOCUS	      equ 0x00000400	; window has mouse focus
SDL_WINDOW_EXTERNAL	          equ 0x00000800
SDL_WINDOW_HIGH_PIXEL_DENSITY      equ 0x00002000

; Used to indicate that you don't care what the window position is.

SDL_WINDOWPOS_UNDEFINED_MASK  equ 0x1FFF0000
SDL_WINDOWPOS_UNDEFINED       equ SDL_WINDOWPOS_UNDEFINED_MASK | 0

; Used to indicate that the window position should be centered.

SDL_WINDOWPOS_CENTERED_MASK   equ 0x2FFF0000
SDL_WINDOWPOS_CENTERED	      equ SDL_WINDOWPOS_CENTERED_MASK | 0


; The access pattern allowed for a texture.

SDL_TEXTUREACCESS_STATIC    equ 0     ; Changes rarely, not lockable
SDL_TEXTUREACCESS_STREAMING equ 1     ; Changes frequently, lockable
SDL_TEXTUREACCESS_TARGET    equ 2     ; Texture can be used as a render target

; The texture channel modulation used in SDL_RenderCopy().

SDL_TEXTUREMODULATE_NONE  equ 0x00000000	; No modulation
SDL_TEXTUREMODULATE_COLOR equ 0x00000001	; srcC equ srcC * color
SDL_TEXTUREMODULATE_ALPHA equ 0x00000002	; srcA equ srcA * alpha

; Flip constants for SDL_RenderTextureRotated

SDL_FLIP_NONE	    equ 0x00000000	; Do not flip
SDL_FLIP_HORIZONTAL equ 0x00000001	; flip horizontally
SDL_FLIP_VERTICAL   equ 0x00000002	; flip vertically


SDL_SCALEMODE_INVALID equ -1
SDL_SCALEMODE_NEAREST equ 0        ; nearest pixel sampling
SDL_SCALEMODE_LINEAR equ 1         ; linear filtering


; The blend mode used in SDL_RenderCopy() and drawing operations.

SDL_BLENDMODE_NONE equ 0x00000000 	; no blending
					; dstRGBA equ srcRGBA
SDL_BLENDMODE_BLEND equ 0x00000001	; alpha blending
					; dstRGB equ (srcRGB * srcA) + (dstRGB * (1-srcA))
					; dstA equ srcA + (dstA * (1-srcA))
SDL_BLENDMODE_ADD equ 0x00000002		; additive blending
					; dstRGB equ (srcRGB * srcA) + dstRGB
					; dstA equ dstA
SDL_BLENDMODE_MOD equ 0x00000004		; color modulate
					; dstRGB equ srcRGB * dstRGB
					; dstA equ dstA */

; Surface flags

SDL_SWSURFACE equ 0	    ; Just here for compatibility
SDL_PREALLOC  equ 0x00000001  ; Surface uses preallocated memory
SDL_RLEACCEL  equ 0x00000002  ; Surface is RLE encoded
SDL_DONTFREE  equ 0x00000004  ; Surface is referenced internally

; Transparency definitions

SDL_ALPHA_OPAQUE      equ 255
SDL_ALPHA_TRANSPARENT equ 0

; Pixel type

SDL_PIXELTYPE_UNKNOWN  equ 0
SDL_PIXELTYPE_INDEX1   equ 1
SDL_PIXELTYPE_INDEX4   equ 2
SDL_PIXELTYPE_INDEX8   equ 3
SDL_PIXELTYPE_PACKED8  equ 4
SDL_PIXELTYPE_PACKED16 equ 5
SDL_PIXELTYPE_PACKED32 equ 6
SDL_PIXELTYPE_ARRAYU8  equ 7
SDL_PIXELTYPE_ARRAYU16 equ 8
SDL_PIXELTYPE_ARRAYU32 equ 9
SDL_PIXELTYPE_ARRAYF16 equ 10
SDL_PIXELTYPE_ARRAYF32 equ 11

; Bitmap pixel order, high bit -> low bit

SDL_BITMAPORDER_NONE equ 0
SDL_BITMAPORDER_4321 equ 1
SDL_BITMAPORDER_1234 equ 2

; Packed component order high bit -> low bit

SDL_PACKEDORDER_NONE equ 0
SDL_PACKEDORDER_XRGB equ 1
SDL_PACKEDORDER_RGBX equ 2
SDL_PACKEDORDER_ARGB equ 3
SDL_PACKEDORDER_RGBA equ 4
SDL_PACKEDORDER_XBGR equ 5
SDL_PACKEDORDER_BGRX equ 6
SDL_PACKEDORDER_ABGR equ 7
SDL_PACKEDORDER_BGRA equ 8

; Array component order low byte -> high byte

SDL_ARRAYORDER_NONE equ 0
SDL_ARRAYORDER_RGB  equ 1
SDL_ARRAYORDER_RGBA equ 2
SDL_ARRAYORDER_ARGB equ 3
SDL_ARRAYORDER_BGR  equ 4
SDL_ARRAYORDER_BGRA equ 5
SDL_ARRAYORDER_ABGR equ 6

; Packed component layout

SDL_PACKEDLAYOUT_NONE	 equ 0
SDL_PACKEDLAYOUT_332	 equ 1
SDL_PACKEDLAYOUT_4444	 equ 2
SDL_PACKEDLAYOUT_1555	 equ 3
SDL_PACKEDLAYOUT_5551	 equ 4
SDL_PACKEDLAYOUT_565	 equ 5
SDL_PACKEDLAYOUT_8888	 equ 6
SDL_PACKEDLAYOUT_2101010 equ 7
SDL_PACKEDLAYOUT_1010102 equ 8

%define SDL_DEFINE_PIXELFORMAT(typex, orderx, layoutx, bitsx, bytesx) \
	((1 << 28) | ((typex) << 24) | ((orderx) << 20) | ((layoutx) << 16) | ((bitsx) << 8) | (bytesx))


SDL_PIXELFORMAT_UNKNOWN   equ 0
SDL_PIXELFORMAT_INDEX1LSB equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_INDEX1, SDL_BITMAPORDER_4321, 0, 1, 0)
SDL_PIXELFORMAT_INDEX1MSB equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_INDEX1, SDL_BITMAPORDER_1234, 0, 1, 0)
SDL_PIXELFORMAT_INDEX4LSB equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_INDEX4, SDL_BITMAPORDER_4321, 0, 4, 0)
SDL_PIXELFORMAT_INDEX4MSB equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_INDEX4, SDL_BITMAPORDER_1234, 0, 4, 0)
SDL_PIXELFORMAT_INDEX8 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_INDEX8, 0, 0, 8, 1)
SDL_PIXELFORMAT_RGB332 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED8, SDL_PACKEDORDER_XRGB, SDL_PACKEDLAYOUT_332, 8, 1)
SDL_PIXELFORMAT_RGB444 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_XRGB, SDL_PACKEDLAYOUT_4444, 12, 2)
SDL_PIXELFORMAT_RGB555 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_XRGB, SDL_PACKEDLAYOUT_1555, 15, 2)
SDL_PIXELFORMAT_BGR555 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_XBGR, SDL_PACKEDLAYOUT_1555, 15, 2)
SDL_PIXELFORMAT_ARGB4444 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_ARGB, SDL_PACKEDLAYOUT_4444, 16, 2)
SDL_PIXELFORMAT_RGBA4444 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_RGBA, SDL_PACKEDLAYOUT_4444, 16, 2)
SDL_PIXELFORMAT_ABGR4444 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_ABGR, SDL_PACKEDLAYOUT_4444, 16, 2)
SDL_PIXELFORMAT_BGRA4444 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_BGRA, SDL_PACKEDLAYOUT_4444, 16, 2)
SDL_PIXELFORMAT_ARGB1555 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_ARGB, SDL_PACKEDLAYOUT_1555, 16, 2)
SDL_PIXELFORMAT_RGBA5551 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_RGBA, SDL_PACKEDLAYOUT_5551, 16, 2)
SDL_PIXELFORMAT_ABGR1555 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_ABGR, SDL_PACKEDLAYOUT_1555, 16, 2)
SDL_PIXELFORMAT_BGRA5551 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_BGRA, SDL_PACKEDLAYOUT_5551, 16, 2)
SDL_PIXELFORMAT_RGB565 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_XRGB, SDL_PACKEDLAYOUT_565, 16, 2)
SDL_PIXELFORMAT_BGR565 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED16, SDL_PACKEDORDER_XBGR, SDL_PACKEDLAYOUT_565, 16, 2)
SDL_PIXELFORMAT_RGB24 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_ARRAYU8, SDL_ARRAYORDER_RGB, 0, 24, 3)
SDL_PIXELFORMAT_BGR24 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_ARRAYU8, SDL_ARRAYORDER_BGR, 0, 24, 3)
SDL_PIXELFORMAT_RGB888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_XRGB, SDL_PACKEDLAYOUT_8888, 24, 4)
SDL_PIXELFORMAT_RGBX8888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_RGBX, SDL_PACKEDLAYOUT_8888, 24, 4)
SDL_PIXELFORMAT_BGR888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_XBGR, SDL_PACKEDLAYOUT_8888, 24, 4)
SDL_PIXELFORMAT_BGRX8888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_BGRX, SDL_PACKEDLAYOUT_8888, 24, 4)
SDL_PIXELFORMAT_ARGB8888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_ARGB, SDL_PACKEDLAYOUT_8888, 32, 4)
SDL_PIXELFORMAT_RGBA8888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_RGBA, SDL_PACKEDLAYOUT_8888, 32, 4)
SDL_PIXELFORMAT_ABGR8888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_ABGR, SDL_PACKEDLAYOUT_8888, 32, 4)
SDL_PIXELFORMAT_BGRA8888 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_BGRA, SDL_PACKEDLAYOUT_8888, 32, 4)
SDL_PIXELFORMAT_ARGB2101010 equ SDL_DEFINE_PIXELFORMAT(SDL_PIXELTYPE_PACKED32, SDL_PACKEDORDER_ARGB, SDL_PACKEDLAYOUT_2101010, 32, 4)

SDL_PIXELFORMAT_YV12 equ 'YV12'
SDL_PIXELFORMAT_IYUV equ 'IYUV'
SDL_PIXELFORMAT_YUY2 equ 'YUY2'
SDL_PIXELFORMAT_UYVY equ 'UYVY'
SDL_PIXELFORMAT_YVYU equ 'YVYU'

; Audio format flags

AUDIO_U8     equ 0x0008		; Unsigned 8-bit samples */
AUDIO_S8     equ 0x8008		; Signed 8-bit samples */
AUDIO_U16LSB equ 0x0010		; Unsigned 16-bit samples */
AUDIO_S16LSB equ 0x8010		; Signed 16-bit samples */
AUDIO_U16MSB equ 0x1010		; As above, but big-endian byte order */
AUDIO_S16MSB equ 0x9010		; As above, but big-endian byte order */
AUDIO_U16    equ AUDIO_U16LSB
AUDIO_S16    equ AUDIO_S16LSB
AUDIO_S32LSB equ 0x8020		; 32-bit integer samples */
AUDIO_S32MSB equ 0x9020		; As above, but big-endian byte order */
AUDIO_S32    equ AUDIO_S32LSB
AUDIO_F32LSB equ 0x8120		; 32-bit floating point samples */
AUDIO_F32MSB equ 0x9120		; As above, but big-endian byte order */
AUDIO_F32    equ AUDIO_F32LSB
AUDIO_U16SYS equ AUDIO_U16LSB
AUDIO_S16SYS equ AUDIO_S16LSB
AUDIO_S32SYS equ AUDIO_S32LSB
AUDIO_F32SYS equ AUDIO_F32LSB

; The types of events that can be delivered

SDL_EVENT_FIRST		     equ 0
SDL_EVENT_QUIT		     equ 0x100	 ; User-requested quit
SDL_EVENT_TERMINATING	     equ 0x101	 ; The application is being terminated by the OS
					 ; Called on iOS in applicationWillTerminate()
					 ; Called on Android in onDestroy()
SDL_EVENT_LOW_MEMORY	     equ 0x102	 ; The application is low on memory free memory if possible.
					 ; Called on iOS in applicationDidReceiveMemoryWarning()
					 ; Called on Android in onLowMemory()
SDL_EVENT_WILL_ENTER_BACKGROUND  equ 0x103	 ; The application is about to enter the background
					 ; Called on iOS in applicationWillResignActive()
					 ; Called on Android in onPause()
SDL_EVENT_DID_ENTER_BACKGROUND   equ 0x104	 ; The application did enter the background and may not get CPU for some time
					 ; Called on iOS in applicationDidEnterBackground()
					 ; Called on Android in onPause()
SDL_EVENT_WILL_ENTER_FOREGROUND  equ 0x105	 ; The application is about to enter the foreground
					 ; Called on iOS in applicationWillEnterForeground()
					 ; Called on Android in onResume()
SDL_EVENT_DID_ENTER_FOREGROUND   equ 0x106	 ; The application is now interactive
					 ; Called on iOS in applicationDidBecomeActive()
					 ; Called on Android in onResume()

SDL_EVENT_KEY_DOWN		     equ 0x300	 ; Key pressed
SDL_EVENT_KEY_UP		     equ 0x301	 ; Key released
SDL_EVENT_TEXT_EDITING 	     equ 0x302	 ; Keyboard text editing (composition)
SDL_EVENT_TEXT_INPUT		 equ 0x303	 ; Keyboard text input
SDL_EVENT_MOUSE_MOTION 	     equ 0x400	 ; Mouse moved
SDL_EVENT_MOUSE_BUTTON_DOWN	     equ 0x401	 ; Mouse button pressed
SDL_EVENT_MOUSE_BUTTON_UP	     equ 0x402	 ; Mouse button released
SDL_EVENT_MOUSE_WHEEL		     equ 0x403	 ; Mouse wheel motion
SDL_EVENT_JOYSTICK_AXIS_MOTION	     equ 0x600	 ; Joystick axis motion
SDL_EVENT_JOYSTICK_BALL_MOTION	     equ 0x601	 ; Joystick trackball motion
SDL_EVENT_JOYSTICK_HAT_MOTION	     equ 0x602	 ; Joystick hat position change
SDL_EVENT_JOYSTICK_BUTTON_DOWN	     equ 0x603	 ; Joystick button pressed
SDL_EVENT_JOYSTICK_BUTTON_UP 	     equ 0x604	 ; Joystick button released
SDL_EVENT_JOYSTICK_ADDED	     equ 0x605	 ; A new joystick has been inserted into the system
SDL_EVENT_JOYSTICK_REMOVED	     equ 0x606	 ; An opened joystick has been removed
SDL_EVENT_GAMEPAD_AXIS_MOTION     equ 0x650	 ; Game controller axis motion
SDL_EVENT_GAMEPAD_BUTTON_DOWN     equ 0x651	 ; Game controller button pressed
SDL_EVENT_GAMEPAD_BUTTON_UP	     equ 0x652	 ; Game controller button released
SDL_EVENT_GAMEPAD_ADDED    equ 0x653	 ; A new Game controller has been inserted into the system
SDL_EVENT_GAMEPAD_REMOVED  equ 0x654	 ; An opened Game controller has been removed
SDL_EVENT_GAMEPAD_REMAPPED equ 0x655	 ; The controller mapping was updated
SDL_EVENT_FINGER_DOWN		     equ 0x700
SDL_EVENT_FINGER_UP		     equ 0x701
SDL_EVENT_FINGER_MOTION	     equ 0x702
SDL_EVENT_CLIPBOARD_UPDATE	     equ 0x900	 ; The clipboard changed
SDL_EVENT_DROP_FILE		     equ 0x1000	 ; The system requests a file open
SDL_EVENT_RENDER_TARGETS_RESET     equ 0x2000	 ; The render targets have been reset
SDL_EVENT_USER		     equ 0x8000
SDL_EVENT_LAST		     equ 0xFFFF

; Keyboard scancodes

SDL_SCANCODE_UNKNOWN equ 0
SDL_SCANCODE_A equ 4
SDL_SCANCODE_B equ 5
SDL_SCANCODE_C equ 6
SDL_SCANCODE_D equ 7
SDL_SCANCODE_E equ 8
SDL_SCANCODE_F equ 9
SDL_SCANCODE_G equ 10
SDL_SCANCODE_H equ 11
SDL_SCANCODE_I equ 12
SDL_SCANCODE_J equ 13
SDL_SCANCODE_K equ 14
SDL_SCANCODE_L equ 15
SDL_SCANCODE_M equ 16
SDL_SCANCODE_N equ 17
SDL_SCANCODE_O equ 18
SDL_SCANCODE_P equ 19
SDL_SCANCODE_Q equ 20
SDL_SCANCODE_R equ 21
SDL_SCANCODE_S equ 22
SDL_SCANCODE_T equ 23
SDL_SCANCODE_U equ 24
SDL_SCANCODE_V equ 25
SDL_SCANCODE_W equ 26
SDL_SCANCODE_X equ 27
SDL_SCANCODE_Y equ 28
SDL_SCANCODE_Z equ 29
SDL_SCANCODE_1 equ 30
SDL_SCANCODE_2 equ 31
SDL_SCANCODE_3 equ 32
SDL_SCANCODE_4 equ 33
SDL_SCANCODE_5 equ 34
SDL_SCANCODE_6 equ 35
SDL_SCANCODE_7 equ 36
SDL_SCANCODE_8 equ 37
SDL_SCANCODE_9 equ 38
SDL_SCANCODE_0 equ 39
SDL_SCANCODE_RETURN equ 40
SDL_SCANCODE_ESCAPE equ 41
SDL_SCANCODE_BACKSPACE equ 42
SDL_SCANCODE_TAB equ 43
SDL_SCANCODE_SPACE equ 44
SDL_SCANCODE_MINUS equ 45
SDL_SCANCODE_EQUALS equ 46
SDL_SCANCODE_LEFTBRACKET equ 47
SDL_SCANCODE_RIGHTBRACKET equ 48
SDL_SCANCODE_BACKSLASH equ 49
SDL_SCANCODE_NONUSHASH equ 50
SDL_SCANCODE_SEMICOLON equ 51
SDL_SCANCODE_APOSTROPHE equ 52
SDL_SCANCODE_GRAVE equ 53
SDL_SCANCODE_COMMA equ 54
SDL_SCANCODE_PERIOD equ 55
SDL_SCANCODE_SLASH equ 56
SDL_SCANCODE_CAPSLOCK equ 57
SDL_SCANCODE_F1 equ 58
SDL_SCANCODE_F2 equ 59
SDL_SCANCODE_F3 equ 60
SDL_SCANCODE_F4 equ 61
SDL_SCANCODE_F5 equ 62
SDL_SCANCODE_F6 equ 63
SDL_SCANCODE_F7 equ 64
SDL_SCANCODE_F8 equ 65
SDL_SCANCODE_F9 equ 66
SDL_SCANCODE_F10 equ 67
SDL_SCANCODE_F11 equ 68
SDL_SCANCODE_F12 equ 69
SDL_SCANCODE_PRINTSCREEN equ 70
SDL_SCANCODE_SCROLLLOCK equ 71
SDL_SCANCODE_PAUSE equ 72
SDL_SCANCODE_INSERT equ 73
SDL_SCANCODE_HOME equ 74
SDL_SCANCODE_PAGEUP equ 75
SDL_SCANCODE_DELETE equ 76
SDL_SCANCODE_END equ 77
SDL_SCANCODE_PAGEDOWN equ 78
SDL_SCANCODE_RIGHT equ 79
SDL_SCANCODE_LEFT equ 80
SDL_SCANCODE_DOWN equ 81
SDL_SCANCODE_UP equ 82
SDL_SCANCODE_NUMLOCKCLEAR equ 83
SDL_SCANCODE_KP_DIVIDE equ 84
SDL_SCANCODE_KP_MULTIPLY equ 85
SDL_SCANCODE_KP_MINUS equ 86
SDL_SCANCODE_KP_PLUS equ 87
SDL_SCANCODE_KP_ENTER equ 88
SDL_SCANCODE_KP_1 equ 89
SDL_SCANCODE_KP_2 equ 90
SDL_SCANCODE_KP_3 equ 91
SDL_SCANCODE_KP_4 equ 92
SDL_SCANCODE_KP_5 equ 93
SDL_SCANCODE_KP_6 equ 94
SDL_SCANCODE_KP_7 equ 95
SDL_SCANCODE_KP_8 equ 96
SDL_SCANCODE_KP_9 equ 97
SDL_SCANCODE_KP_0 equ 98
SDL_SCANCODE_KP_PERIOD equ 99
SDL_SCANCODE_NONUSBACKSLASH equ 100
SDL_SCANCODE_APPLICATION equ 101
SDL_SCANCODE_POWER equ 102
SDL_SCANCODE_KP_EQUALS equ 103
SDL_SCANCODE_F13 equ 104
SDL_SCANCODE_F14 equ 105
SDL_SCANCODE_F15 equ 106
SDL_SCANCODE_F16 equ 107
SDL_SCANCODE_F17 equ 108
SDL_SCANCODE_F18 equ 109
SDL_SCANCODE_F19 equ 110
SDL_SCANCODE_F20 equ 111
SDL_SCANCODE_F21 equ 112
SDL_SCANCODE_F22 equ 113
SDL_SCANCODE_F23 equ 114
SDL_SCANCODE_F24 equ 115
SDL_SCANCODE_EXECUTE equ 116
SDL_SCANCODE_HELP equ 117
SDL_SCANCODE_MENU equ 118
SDL_SCANCODE_SELECT equ 119
SDL_SCANCODE_STOP equ 120
SDL_SCANCODE_AGAIN equ 121
SDL_SCANCODE_UNDO equ 122
SDL_SCANCODE_CUT equ 123
SDL_SCANCODE_COPY equ 124
SDL_SCANCODE_PASTE equ 125
SDL_SCANCODE_FIND equ 126
SDL_SCANCODE_MUTE equ 127
SDL_SCANCODE_VOLUMEUP equ 128
SDL_SCANCODE_VOLUMEDOWN equ 129
SDL_SCANCODE_KP_COMMA equ 133
SDL_SCANCODE_KP_EQUALSAS400 equ 134
SDL_SCANCODE_INTERNATIONAL1 equ 135
SDL_SCANCODE_INTERNATIONAL2 equ 136
SDL_SCANCODE_INTERNATIONAL3 equ 137
SDL_SCANCODE_INTERNATIONAL4 equ 138
SDL_SCANCODE_INTERNATIONAL5 equ 139
SDL_SCANCODE_INTERNATIONAL6 equ 140
SDL_SCANCODE_INTERNATIONAL7 equ 141
SDL_SCANCODE_INTERNATIONAL8 equ 142
SDL_SCANCODE_INTERNATIONAL9 equ 143
SDL_SCANCODE_LANG1 equ 144
SDL_SCANCODE_LANG2 equ 145
SDL_SCANCODE_LANG3 equ 146
SDL_SCANCODE_LANG4 equ 147
SDL_SCANCODE_LANG5 equ 148
SDL_SCANCODE_LANG6 equ 149
SDL_SCANCODE_LANG7 equ 150
SDL_SCANCODE_LANG8 equ 151
SDL_SCANCODE_LANG9 equ 152
SDL_SCANCODE_ALTERASE equ 153
SDL_SCANCODE_SYSREQ equ 154
SDL_SCANCODE_CANCEL equ 155
SDL_SCANCODE_CLEAR equ 156
SDL_SCANCODE_PRIOR equ 157
SDL_SCANCODE_RETURN2 equ 158
SDL_SCANCODE_SEPARATOR equ 159
SDL_SCANCODE_OUT equ 160
SDL_SCANCODE_OPER equ 161
SDL_SCANCODE_CLEARAGAIN equ 162
SDL_SCANCODE_CRSEL equ 163
SDL_SCANCODE_EXSEL equ 164
SDL_SCANCODE_KP_00 equ 176
SDL_SCANCODE_KP_000 equ 177
SDL_SCANCODE_THOUSANDSSEPARATOR equ 178
SDL_SCANCODE_DECIMALSEPARATOR equ 179
SDL_SCANCODE_CURRENCYUNIT equ 180
SDL_SCANCODE_CURRENCYSUBUNIT equ 181
SDL_SCANCODE_KP_LEFTPAREN equ 182
SDL_SCANCODE_KP_RIGHTPAREN equ 183
SDL_SCANCODE_KP_LEFTBRACE equ 184
SDL_SCANCODE_KP_RIGHTBRACE equ 185
SDL_SCANCODE_KP_TAB equ 186
SDL_SCANCODE_KP_BACKSPACE equ 187
SDL_SCANCODE_KP_A equ 188
SDL_SCANCODE_KP_B equ 189
SDL_SCANCODE_KP_C equ 190
SDL_SCANCODE_KP_D equ 191
SDL_SCANCODE_KP_E equ 192
SDL_SCANCODE_KP_F equ 193
SDL_SCANCODE_KP_XOR equ 194
SDL_SCANCODE_KP_POWER equ 195
SDL_SCANCODE_KP_PERCENT equ 196
SDL_SCANCODE_KP_LESS equ 197
SDL_SCANCODE_KP_GREATER equ 198
SDL_SCANCODE_KP_AMPERSAND equ 199
SDL_SCANCODE_KP_DBLAMPERSAND equ 200
SDL_SCANCODE_KP_VERTICALBAR equ 201
SDL_SCANCODE_KP_DBLVERTICALBAR equ 202
SDL_SCANCODE_KP_COLON equ 203
SDL_SCANCODE_KP_HASH equ 204
SDL_SCANCODE_KP_SPACE equ 205
SDL_SCANCODE_KP_AT equ 206
SDL_SCANCODE_KP_EXCLAM equ 207
SDL_SCANCODE_KP_MEMSTORE equ 208
SDL_SCANCODE_KP_MEMRECALL equ 209
SDL_SCANCODE_KP_MEMCLEAR equ 210
SDL_SCANCODE_KP_MEMADD equ 211
SDL_SCANCODE_KP_MEMSUBTRACT equ 212
SDL_SCANCODE_KP_MEMMULTIPLY equ 213
SDL_SCANCODE_KP_MEMDIVIDE equ 214
SDL_SCANCODE_KP_PLUSMINUS equ 215
SDL_SCANCODE_KP_CLEAR equ 216
SDL_SCANCODE_KP_CLEARENTRY equ 217
SDL_SCANCODE_KP_BINARY equ 218
SDL_SCANCODE_KP_OCTAL equ 219
SDL_SCANCODE_KP_DECIMAL equ 220
SDL_SCANCODE_KP_HEXADECIMAL equ 221
SDL_SCANCODE_LCTRL equ 224
SDL_SCANCODE_LSHIFT equ 225
SDL_SCANCODE_LALT equ 226
SDL_SCANCODE_LGUI equ 227
SDL_SCANCODE_RCTRL equ 228
SDL_SCANCODE_RSHIFT equ 229
SDL_SCANCODE_RALT equ 230
SDL_SCANCODE_RGUI equ 231
SDL_SCANCODE_MODE equ 257
SDL_SCANCODE_AUDIONEXT equ 258
SDL_SCANCODE_AUDIOPREV equ 259
SDL_SCANCODE_AUDIOSTOP equ 260
SDL_SCANCODE_AUDIOPLAY equ 261
SDL_SCANCODE_AUDIOMUTE equ 262
SDL_SCANCODE_MEDIASELECT equ 263
SDL_SCANCODE_WWW equ 264
SDL_SCANCODE_MAIL equ 265
SDL_SCANCODE_CALCULATOR equ 266
SDL_SCANCODE_COMPUTER equ 267
SDL_SCANCODE_AC_SEARCH equ 268
SDL_SCANCODE_AC_HOME equ 269
SDL_SCANCODE_AC_BACK equ 270
SDL_SCANCODE_AC_FORWARD equ 271
SDL_SCANCODE_AC_STOP equ 272
SDL_SCANCODE_AC_REFRESH equ 273
SDL_SCANCODE_AC_BOOKMARKS equ 274
SDL_SCANCODE_BRIGHTNESSDOWN equ 275
SDL_SCANCODE_BRIGHTNESSUP equ 276
SDL_SCANCODE_DISPLAYSWITCH equ 277
SDL_SCANCODE_KBDILLUMTOGGLE equ 278
SDL_SCANCODE_KBDILLUMDOWN equ 279
SDL_SCANCODE_KBDILLUMUP equ 280
SDL_SCANCODE_EJECT equ 281
SDL_SCANCODE_SLEEP equ 282
SDL_SCANCODE_APP1 equ 283
SDL_SCANCODE_APP2 equ 284
SDL_NUM_SCANCODES equ 512

; SDL_MessageBox flags

SDL_MESSAGEBOX_ERROR	    equ 0x00000010
SDL_MESSAGEBOX_WARNING	    equ 0x00000020
SDL_MESSAGEBOX_INFORMATION  equ 0x00000040
SDL_MESSAGEBOX_BUTTONS_LEFT_TO_RIGHT equ 0x00000080
SDL_MESSAGEBOX_BUTTONS_RIGHT_TO_LEFT equ 0x00000100
}
