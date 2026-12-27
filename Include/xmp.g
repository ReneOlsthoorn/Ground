
// libxmp: plays MOD, XM, S3M, IT and many other tracker formats. The structures match libxmp 4.7.

dll xmp function xmp_create_context() : ptr;
dll xmp function xmp_free_context(ptr context);
dll xmp function xmp_load_module(ptr context, string filename) : i32;		// 0 = ok, negative = error
dll xmp function xmp_release_module(ptr context);
dll xmp function xmp_get_module_info(ptr context, ptr moduleInfo);
dll xmp function xmp_start_player(ptr context, i32 sampleRate, i32 format) : i32;	// format 0 = signed 16 bit stereo
dll xmp function xmp_play_frame(ptr context) : i32;		// makes 1 tick of music. 0 = ok
dll xmp function xmp_get_frame_info(ptr context, ptr frameInfo);
dll xmp function xmp_end_player(ptr context);
dll xmp function xmp_set_player(ptr context, i32 parameter, i32 value) : i32;
dll xmp function xmp_get_player(ptr context, i32 parameter) : i32;
dll xmp function xmp_set_position(ptr context, i32 songPos) : i32;
dll xmp function xmp_next_position(ptr context) : i32;
dll xmp function xmp_prev_position(ptr context) : i32;
dll xmp function xmp_restart_module(ptr context);
dll xmp function xmp_stop_module(ptr context);
dll xmp function xmp_channel_mute(ptr context, i32 channel, i32 status) : i32;	// 0 = play, 1 = mute

#define XMP_PLAYER_VOLUME 7
#define XMP_EVENT_SIZE 8


class XmpFrameInfo size 1616 {
	i32 pos;				// position in the songlist
	i32 pattern;
	i32 row;
	i32 numRows;			// number of rows in this pattern
	i32 frame;				// tick within the row
	i32 speed;
	i32 bpm;
	i32 time;				// in milliseconds
	i32 totalTime;
	i32 frameTime;			// in microseconds
	ptr buffer;				// the sound of this tick
	i32 bufferSize;			// in bytes
	i32 totalSize;
	i32 volume;
	i32 loopCount;
	i32 virtChannels;
	i32 virtUsed;
	i32 sequence;
	// followed by the info of 64 channels, 24 bytes each
}


class XmpModuleInfo {
	u64 md5Low;
	u64 md5High;
	i32 volBase;
	ptr mod;				// XmpModule*
	ptr comment;
	i32 numSequences;
	ptr seqData;
}


class XmpModule {
	byte64 name;
	byte64 type;
	i32 pat;				// number of patterns
	i32 trk;				// number of tracks
	i32 chn;				// number of channels
	i32 ins;
	i32 smp;
	i32 spd;
	i32 bpm;
	i32 len;				// number of elements in the songlist
	i32 rst;
	i32 gvl;
	ptr patterns;			// table of pointers. A pattern is: i32 rows, followed by an i32 tracknumber for each channel.
	ptr tracks;				// table of pointers. A track is: i32 rows, followed by an XmpEvent for each row.
}


class XmpEvent {
	u8 note;				// 0 = no note. For a MOD file: 49 = C-1, 50 = C#1, etc. 129 and up = key off, cut, fade
	u8 ins;
	u8 vol;
	u8 fxt;					// effect type
	u8 fxp;					// effect parameter
	u8 f2t;
	u8 f2p;
	u8 flag;
}
