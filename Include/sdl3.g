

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
