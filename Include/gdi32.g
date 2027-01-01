
dll gdi32 function CreateCompatibleDC(ptr hdc);
dll gdi32 function DeleteDC(ptr hdc);
dll gdi32 function CreateCompatibleBitmap(ptr hdc, int cx, int cy);
dll gdi32 function DeleteObject(ptr obj) : bool;
dll gdi32 function SelectObject(ptr hdc, ptr obj) : ptr;
dll gdi32 function BitBlt(ptr hdc, int x, int y, int cx, int cy, ptr hdcSrc, int x1, int y1, i32 rop) : bool;
dll gdi32 function GetDIBits(ptr hdc, ptr bmp, int start, int cLines, ptr lpvBits, ptr lpbmi, int usage) : int;
dll gdi32 function GetObjectA(ptr handle, int c, ptr pv) : int;

asm equates {
; General constants

GDI_ERROR  equ 0FFFFFFFFh
HGDI_ERROR equ 0FFFFFFFFh

; Binary raster operations

R2_BLACK       equ 1
R2_NOTMERGEPEN equ 2
R2_MASKNOTPEN  equ 3
R2_NOTCOPYPEN  equ 4
R2_MASKPENNOT  equ 5
R2_NOT	       equ 6
R2_XORPEN      equ 7
R2_NOTMASKPEN  equ 8
R2_MASKPEN     equ 9
R2_NOTXORPEN   equ 10
R2_NOP	       equ 11
R2_MERGENOTPEN equ 12
R2_COPYPEN     equ 13
R2_MERGEPENNOT equ 14
R2_MERGEPEN    equ 15
R2_WHITE       equ 16

; Raster operations

SRCCOPY     equ 00CC0020h
SRCPAINT    equ 00EE0086h
SRCAND	    equ 008800C6h
SRCINVERT   equ 00660046h
SRCERASE    equ 00440328h
NOTSRCCOPY  equ 00330008h
NOTSRCERASE equ 001100A6h
MERGECOPY   equ 00C000CAh
MERGEPAINT  equ 00BB0226h
PATCOPY     equ 00F00021h
PATPAINT    equ 00FB0A09h
PATINVERT   equ 005A0049h
DSTINVERT   equ 00550009h
BLACKNESS   equ 00000042h
WHITENESS   equ 00FF0062h

; Region flags

ERROR	      equ 0
NULLREGION    equ 1
SIMPLEREGION  equ 2
COMPLEXREGION equ 3

; CombineRgn styles

RGN_AND  equ 1
RGN_OR	 equ 2
RGN_XOR  equ 3
RGN_DIFF equ 4
RGN_COPY equ 5

; StretchBlt modes

BLACKONWHITE equ 1
WHITEONBLACK equ 2
COLORONCOLOR equ 3
HALFTONE     equ 4
STRETCH_ANDSCANS    equ BLACKONWHITE
STRETCH_ORSCANS     equ WHITEONBLACK
STRETCH_DELETESCANS equ COLORONCOLOR
STRETCH_HALFTONE    equ HALFTONE

; PolyFill modes

ALTERNATE equ 1
WINDING   equ 2

; Background modes

TRANSPARENT equ 1
OPAQUE	    equ 2

; Point types

PT_CLOSEFIGURE equ 1
PT_LINETO      equ 2
PT_BEZIERTO    equ 4
PT_MOVETO      equ 6

; Mapping modes

MM_TEXT        equ 1
MM_LOMETRIC    equ 2
MM_HIMETRIC    equ 3
MM_LOENGLISH   equ 4
MM_HIENGLISH   equ 5
MM_TWIPS       equ 6
MM_ISOTROPIC   equ 7
MM_ANISOTROPIC equ 8

; Coordinate modes

$ABSOLUTE equ 1
RELATIVE equ 2

; Stock logical objects

WHITE_BRUSH	    equ 0
LTGRAY_BRUSH	    equ 1
GRAY_BRUSH	    equ 2
DKGRAY_BRUSH	    equ 3
BLACK_BRUSH	    equ 4
NULL_BRUSH	    equ 5
HOLLOW_BRUSH	    equ NULL_BRUSH
WHITE_PEN	    equ 6
BLACK_PEN	    equ 7
NULL_PEN	    equ 8
OEM_FIXED_FONT	    equ 10
ANSI_FIXED_FONT     equ 11
ANSI_VAR_FONT	    equ 12
SYSTEM_FONT	    equ 13
DEVICE_DEFAULT_FONT equ 14
DEFAULT_PALETTE     equ 15
SYSTEM_FIXED_FONT   equ 16
DEFAULT_GUI_FONT    equ 17

; Brush styles

BS_SOLID	 equ 0
BS_NULL 	 equ 1
BS_HOLLOW	 equ BS_NULL
BS_HATCHED	 equ 2
BS_PATTERN	 equ 3
BS_INDEXED	 equ 4
BS_DIBPATTERN	 equ 5
BS_DIBPATTERNPT  equ 6
BS_PATTERN8X8	 equ 7
BS_DIBPATTERN8X8 equ 8
BS_MONOPATTERN	 equ 9

; Hatch styles

HS_HORIZONTAL equ 0
HS_VERTICAL   equ 1
HS_FDIAGONAL  equ 2
HS_BDIAGONAL  equ 3
HS_CROSS      equ 4
HS_DIAGCROSS  equ 5

; Pen styles

PS_SOLID	 equ 0
PS_DASH 	 equ 1
PS_DOT		 equ 2
PS_DASHDOT	 equ 3
PS_DASHDOTDOT	 equ 4
PS_NULL 	 equ 5
PS_INSIDEFRAME	 equ 6
PS_USERSTYLE	 equ 7
PS_ALTERNATE	 equ 8
PS_ENDCAP_ROUND  equ 0
PS_ENDCAP_SQUARE equ 100h
PS_ENDCAP_FLAT	 equ 200h
PS_JOIN_ROUND	 equ 0
PS_JOIN_BEVEL	 equ 1000h
PS_JOIN_MITER	 equ 2000h
PS_COSMETIC	 equ 0
PS_GEOMETRIC	 equ 010000h

; Arc directions

AD_COUNTERCLOCKWISE equ 1
AD_CLOCKWISE	    equ 2

; Text alignment options

TA_NOUPDATECP equ 0
TA_UPDATECP   equ 1
TA_LEFT       equ 0
TA_RIGHT      equ 2
TA_CENTER     equ 6
TA_TOP	      equ 0
TA_BOTTOM     equ 8
TA_BASELINE   equ 24
TA_RTLREADING equ 100h
VTA_BASELINE  equ TA_BASELINE
VTA_LEFT      equ TA_BOTTOM
VTA_RIGHT     equ TA_TOP
VTA_CENTER    equ TA_CENTER
VTA_BOTTOM    equ TA_RIGHT
VTA_TOP       equ TA_LEFT

; ExtTextOut options

ETO_OPAQUE	   equ 0002h
ETO_CLIPPED	   equ 0004h
ETO_GLYPH_INDEX    equ 0010h
ETO_RTLREADING	   equ 0080h
ETO_IGNORELANGUAGE equ 1000h

; Bitmap compression types

BI_RGB	     equ 0
BI_RLE8      equ 1
BI_RLE4      equ 2
BI_BITFIELDS equ 3

; tmPitchAndFamily flags

TMPF_FIXED_PITCH equ 1
TMPF_VECTOR	 equ 2
TMPF_TRUETYPE	 equ 4
TMPF_DEVICE	 equ 8

; Font output precision values

OUT_DEFAULT_PRECIS	  equ 0
OUT_STRING_PRECIS	  equ 1
OUT_CHARACTER_PRECIS	  equ 2
OUT_STROKE_PRECIS	  equ 3
OUT_TT_PRECIS		  equ 4
OUT_DEVICE_PRECIS	  equ 5
OUT_RASTER_PRECIS	  equ 6
OUT_TT_ONLY_PRECIS	  equ 7
OUT_OUTLINE_PRECIS	  equ 8
OUT_SCREEN_OUTLINE_PRECIS equ 9

; Font clipping precision values

CLIP_DEFAULT_PRECIS   equ 0
CLIP_CHARACTER_PRECIS equ 1
CLIP_STROKE_PRECIS    equ 2
CLIP_LH_ANGLES	      equ 10h
CLIP_TT_ALWAYS	      equ 20h
CLIP_EMBEDDED	      equ 80h

; Font output quality values

DEFAULT_QUALITY        equ 0
DRAFT_QUALITY	       equ 1
PROOF_QUALITY	       equ 2
NONANTIALIASED_QUALITY equ 3
ANTIALIASED_QUALITY    equ 4

; Font pitch values

DEFAULT_PITCH  equ 0
FIXED_PITCH    equ 1
VARIABLE_PITCH equ 2
MONO_FONT      equ 8

; Font families

FF_DONTCARE   equ 00h
FF_ROMAN      equ 10h
FF_SWISS      equ 20h
FF_MODERN     equ 30h
FF_SCRIPT     equ 40h
FF_DECORATIVE equ 50h

; Font weights

FW_DONTCARE   equ 0
FW_THIN       equ 100
FW_EXTRALIGHT equ 200
FW_LIGHT      equ 300
FW_NORMAL     equ 400
FW_MEDIUM     equ 500
FW_SEMIBOLD   equ 600
FW_BOLD       equ 700
FW_EXTRABOLD  equ 800
FW_HEAVY      equ 900
FW_ULTRALIGHT equ FW_EXTRALIGHT
FW_REGULAR    equ FW_NORMAL
FW_DEMIBOLD   equ FW_SEMIBOLD
FW_ULTRABOLD  equ FW_EXTRABOLD
FW_BLACK      equ FW_HEAVY

; Character set values

ANSI_CHARSET	    equ 0
DEFAULT_CHARSET     equ 1
SYMBOL_CHARSET	    equ 2
SHIFTJIS_CHARSET    equ 128
HANGEUL_CHARSET     equ 129
GB2312_CHARSET	    equ 134
CHINESEBIG5_CHARSET equ 136
OEM_CHARSET	    equ 255
JOHAB_CHARSET	    equ 130
HEBREW_CHARSET	    equ 177
ARABIC_CHARSET	    equ 178
GREEK_CHARSET	    equ 161
TURKISH_CHARSET     equ 162
VIETNAMESE_CHARSET  equ 163
THAI_CHARSET	    equ 222
EASTEUROPE_CHARSET  equ 238
RUSSIAN_CHARSET     equ 204
MAC_CHARSET	    equ 77
BALTIC_CHARSET	    equ 186

; Pixel format constants

PFD_TYPE_RGBA		  equ 0
PFD_TYPE_COLORINDEX	  equ 1
PFD_MAIN_PLANE		  equ 0
PFD_OVERLAY_PLANE	  equ 1
PFD_UNDERLAY_PLANE	  equ -1
PFD_DOUBLEBUFFER	  equ 1
PFD_STEREO		  equ 2
PFD_DRAW_TO_WINDOW	  equ 4
PFD_DRAW_TO_BITMAP	  equ 8
PFD_SUPPORT_GDI 	  equ 10h
PFD_SUPPORT_OPENGL	  equ 20h
PFD_GENERIC_FORMAT	  equ 40h
PFD_NEED_PALETTE	  equ 80h
PFD_NEED_SYSTEM_PALETTE   equ 100h
PFD_SWAP_EXCHANGE	  equ 200h
PFD_SWAP_COPY		  equ 400h
PFD_SWAP_LAYER_BUFFERS	  equ 800h
PFD_GENERIC_ACCELERATED   equ 1000h
PFD_DEPTH_DONTCARE	  equ 20000000h
PFD_DOUBLEBUFFER_DONTCARE equ 40000000h
PFD_STEREO_DONTCARE	  equ 80000000h
}
