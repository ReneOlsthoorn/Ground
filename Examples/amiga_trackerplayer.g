
#template sdl3

#include graphics_defines1280x720.g
#library sdl3 sdl3.dll SDL3
#library sdl3_image sdl3_image.dll SDL3_image
#library xmp libxmp.dll xmp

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

sdl3.SDL_Init(g.SDL_INIT_VIDEO + g.SDL_INIT_AUDIO);
ptr window = sdl3.SDL_CreateWindow("Trackerplayer", SCREEN_WIDTH, SCREEN_HEIGHT, 0);
#windows  ptr renderer = sdl3.SDL_CreateRenderer(window, "direct3d");
#linux    ptr renderer = sdl3.SDL_CreateRenderer(window, null);
ptr texture = sdl3.SDL_CreateTexture(renderer, g.SDL_PIXELFORMAT_ARGB8888, g.SDL_TEXTUREACCESS_STREAMING, SCREEN_WIDTH, SCREEN_HEIGHT);
sdl3.SDL_SetTextureScaleMode(texture, g.SDL_SCALEMODE_NEAREST);
sdl3.SDL_SetRenderVSync(renderer, 1);

#define SCREENFONT256FILEPATH "image/charset_protracker_16x16.png"
#include screen.g

string soundFile = "sound/mod/chinese dream.mod";
#include soundtracker_xmp.g
if (SoundtrackerInit(soundFile, 100) == false) {
	SimpleMessage("Cannot play " + soundFile);
	SoundtrackerFree();
	sdl3.SDL_Quit();
	return;
}
int nrChannels = gc.min(SoundtrackerNrChannels(), 4);		// there is room for 4 channels on the screen

string[] NoteMapping = [ "C-", "C#", "D-", "D#", "E-", "F-", "F#", "G-", "G#", "A-", "A#", "B-" ];
function GetNoteInfo(int note, int sample, int effect) : string {
	if (note == 0 and sample == 0 and effect == 0) {
		return "        "; // "--- 0000";
	}
	string result;
	if (note != 0) {
		note = gc.max(note - 49, 0);		// libxmp: 49 = C-1
		int octaaf = note / 12;
		int noteWithin = note % 12;
		result = NoteMapping[noteWithin] + (octaaf+1) + " ";
	} else {
		result = "--- ";
	}
	if (sample != 0 or effect != 0) {
		string sampleHex = gc.hex$(sample,1);    // the result of gc.hex$ is temporary, so store it first
		string effectHex = gc.hex$(effect,3);
		result = result + sampleHex + effectHex;
		//result = result + gc.hex$(sample,1) + gc.hex$(effect,3);
	} else
		result = "0000";
	return result;
}


function PrintMusicInfo() {
	gc.fill(g.[screentext_p], SCREEN_TEXTSIZE, ' ');

	int nrRows = SoundtrackerNrRows(soundtrackerPatternNr);

	g.[screen_cursor] = 0;
	for (i in 0..44) {
		int thisRow = soundtrackerRowNr - 22 + i;
		if (thisRow < 0 or thisRow >= nrRows) {
			g.[screen_cursor] = g.[screen_cursor] + SCREEN_TEXTCOLUMNS;
			continue;
		}

		for (v in 0 ..< nrChannels) {
			int note = 0;
			int sample = 0;
			int effect = 0;
			XmpEvent* event = SoundtrackerGetEvent(soundtrackerPatternNr, thisRow, v);
			if (event != null) {
				note = *event.note;
				sample = *event.ins;
				effect = (*event.fxt * 256) + *event.fxp;
			}
			string noteResult = GetNoteInfo(note, sample, effect);

			if (v == 0)
				g.[screen_cursor] = g.[screen_cursor] + 20;
			if (v == 1)
				g.[screen_cursor] = g.[screen_cursor] + 3;
			if (v == 2)
				g.[screen_cursor] = g.[screen_cursor] + 3;
			if (v == 3)
				g.[screen_cursor] = g.[screen_cursor] + 3;
			print(noteResult);
		}
		print("\n");
	}
}

gc.fill(g.[screentext_p], SCREEN_TEXTSIZE, ' ');
gc.fill(g.[screencolor_p], SCREEN_TEXTSIZE, 0x6e);
gc.fill(g.[screencolor_p]+SCREEN_TEXTCOLUMNS*22, SCREEN_TEXTCOLUMNS, 0xe6);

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

	SoundtrackerUpdate();

	sdl3.SDL_LockTexture(texture, null, &pixels, &screenpitch);
	g.[pixels_p] = pixels;
	g.[pixels_screen_p] = pixels;
	PrintMusicInfo();
	ScreenDrawTextLines();
	sdl3.SDL_UnlockTexture(texture);
	sdl3.SDL_RenderTexture(renderer, texture, null, null);

	sdl3.SDL_RenderPresent(renderer);
	frameCount++;
}

SoundtrackerFree();
sdl3.SDL_DestroyTexture(texture);
sdl3.SDL_DestroyRenderer(renderer);
sdl3.SDL_DestroyWindow(window);
sdl3.SDL_Quit();
FreeScreenBuffers();
