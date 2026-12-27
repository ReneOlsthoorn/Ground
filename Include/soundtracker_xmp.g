
// Plays a music module with libxmp through an SDL3 audio stream.
// Call SoundtrackerUpdate() every screenframe. After that, soundtrackerSongPos, soundtrackerPatternNr and
// soundtrackerRowNr tell which row you are hearing at this moment.
// SDL_Init must be called with SDL_INIT_AUDIO.

#define SOUNDTRACKER_FREQ 48000
#define SOUNDTRACKER_BUFFERSIZE 38400		// keep 200 ms of sound ready: 48000 * 4 bytes * 0.2
#define SOUNDTRACKER_MAXTICKS 256

ptr xmpContext = null;
bool xmpIsPlaying = false;
XmpFrameInfo xmpFrameInfo;
XmpModuleInfo xmpModuleInfo;
ptr soundtrackerStream = null;

int soundtrackerSongPos = 0;
int soundtrackerPatternNr = 0;
int soundtrackerRowNr = 0;

// libxmp works ahead of what you hear. So we remember the position of each tick, and where its sound starts in the stream.
int[SOUNDTRACKER_MAXTICKS] tickStart = [] asm;
int[SOUNDTRACKER_MAXTICKS] tickSongPos = [] asm;
int[SOUNDTRACKER_MAXTICKS] tickPatternNr = [] asm;
int[SOUNDTRACKER_MAXTICKS] tickRowNr = [] asm;
int ticksMade = 0;
int ticksHeard = 0;
int soundtrackerBytesMade = 0;

SDL_AudioSpec soundtrackerSpec;
soundtrackerSpec.format = 0x8010;   // SDL_AUDIO_S16LE
soundtrackerSpec.channels = 2;
soundtrackerSpec.freq = SOUNDTRACKER_FREQ;


// volume: 0..100
function SoundtrackerInit(string path, int volume) : bool {
	xmpContext = xmp.xmp_create_context();
	if (xmpContext == null)
		return false;
	if (xmp.xmp_load_module(xmpContext, path) != 0)
		return false;
	xmp.xmp_get_module_info(xmpContext, &xmpModuleInfo);
	if (xmp.xmp_start_player(xmpContext, SOUNDTRACKER_FREQ, 0) != 0)
		return false;
	xmpIsPlaying = true;
	xmp.xmp_set_player(xmpContext, XMP_PLAYER_VOLUME, volume);

	soundtrackerStream = sdl3.SDL_OpenAudioDeviceStream(g.SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK, &soundtrackerSpec, null, null);
	if (soundtrackerStream == null)
		return false;
	sdl3.SDL_ResumeAudioStreamDevice(soundtrackerStream);
	return true;
}

function SoundtrackerUpdate() {
	int queued = sdl3.SDL_GetAudioStreamQueued(soundtrackerStream);
	while (queued < SOUNDTRACKER_BUFFERSIZE) {
		if (xmp.xmp_play_frame(xmpContext) != 0)
			break;
		xmp.xmp_get_frame_info(xmpContext, &xmpFrameInfo);
		int tickNr = ticksMade % SOUNDTRACKER_MAXTICKS;
		tickStart[tickNr] = soundtrackerBytesMade;
		tickSongPos[tickNr] = xmpFrameInfo.pos;
		tickPatternNr[tickNr] = xmpFrameInfo.pattern;
		tickRowNr[tickNr] = xmpFrameInfo.row;
		ticksMade++;
		sdl3.SDL_PutAudioStreamData(soundtrackerStream, xmpFrameInfo.buffer, xmpFrameInfo.bufferSize);
		soundtrackerBytesMade = soundtrackerBytesMade + xmpFrameInfo.bufferSize;
		queued = queued + xmpFrameInfo.bufferSize;
	}

	// Find the last tick that is already playing.
	int bytesHeard = soundtrackerBytesMade - sdl3.SDL_GetAudioStreamQueued(soundtrackerStream);
	while (ticksHeard < ticksMade) {
		int heardNr = ticksHeard % SOUNDTRACKER_MAXTICKS;
		if (tickStart[heardNr] > bytesHeard)
			break;
		soundtrackerSongPos = tickSongPos[heardNr];
		soundtrackerPatternNr = tickPatternNr[heardNr];
		soundtrackerRowNr = tickRowNr[heardNr];
		ticksHeard++;
	}
}

function SoundtrackerNrChannels() : int {
	XmpModule* module = xmpModuleInfo.mod;
	return *module.chn;
}

function SoundtrackerNrRows(int patternNr) : int {
	XmpModule* module = xmpModuleInfo.mod;
	u64* patterns = *module.patterns;
	i32* pattern = patterns[patternNr];
	return pattern[0];
}

// result: XmpEvent*, or null when the track has no such row.
function SoundtrackerGetEvent(int patternNr, int rowNr, int channelNr) : ptr {
	XmpModule* module = xmpModuleInfo.mod;
	u64* patterns = *module.patterns;
	i32* pattern = patterns[patternNr];
	int trackNr = pattern[channelNr + 1];
	u64* tracks = *module.tracks;
	i32* track = tracks[trackNr];
	if (rowNr >= track[0])
		return null;
	return track + 4 + (rowNr * XMP_EVENT_SIZE);
}

function SoundtrackerFree() {
	if (soundtrackerStream != null)
		sdl3.SDL_DestroyAudioStream(soundtrackerStream);
	if (xmpContext != null) {
		if (xmpIsPlaying) {
			xmp.xmp_end_player(xmpContext);
			xmp.xmp_release_module(xmpContext);
		}
		xmp.xmp_free_context(xmpContext);
	}
}
