
#define SCREEN_TEXTCOLUMNS 80
#define SCREEN_TEXTROWS 45
#define SCREEN_TEXTSIZE SCREEN_TEXTCOLUMNS*SCREEN_TEXTROWS
#define FONT_HEIGHT 16
#define FONT_WIDTH_BYTES 2

asm data {
align 16
font32_p  dq 0
font256_p  dq 0
screentext_p  dq 0
screentext_old_p  dq 0
screencolor_p dq 0
screen_cursor dq 0
pixels_screen_p dq 0

ScreenColorPalette:
    dd 0xff000000	; #000000  First 16 colors are C-64 colors.   ;0xffe0e0e0, 0xff808080
	dd 0xfff1f1f1	; #ffffff  white
	dd 0xffac4749	; #993322  red
	dd 0xff78d5d0	; #66ddee  cyan
	dd 0xffac49c1	; #aa3399  purple
	dd 0xff5dc158	; #55bb22  green
	dd 0xff4044cb	; #1133aa  blue   6
	dd 0xffe1e063	; #ffee55  yellow
	dd 0xffaf6821	; #995511  brown
	dd 0xff7E5500	; #663300  dark brown
	dd 0xffd67d7f	; #dd6655  pink  a
	dd 0xff686868	; #444444  dark grey
	dd 0xff8f8f8f	; #777777  grey
	dd 0xffa0eb9c	; #aaff77  light gren
	dd 0xff8898ff	; #5577ff  light blue
	dd 0xffb9b9b9	; #bbbbbb  light grey
}


byte* font32_p_original = cruntime.calloc(1, 256 * 32);
byte* font256_p_original = cruntime.calloc(1, 256 * 256);
g.[font32_p] = font32_p_original;
g.[font256_p] = font256_p_original;
g.[screentext_p] = cruntime.calloc(1, SCREEN_TEXTSIZE);
g.[screentext_old_p] = cruntime.calloc(1, SCREEN_TEXTSIZE);
g.[screencolor_p] = cruntime.calloc(1, SCREEN_TEXTSIZE);

//When using this include, you must define SCREENFONT256FILEPATH like this:
//#define SCREENFONT256FILEPATH "image/charset16x16.png"

ptr fontSurface = sdl3_image.IMG_Load(SCREENFONT256FILEPATH);
if (fontSurface == null) { sdl3.SDL_ShowSimpleMessageBox(g.SDL_MESSAGEBOX_ERROR, "Error", "The file cannot be found!", null); return; }

ptr convertedSurface = sdl3.SDL_ConvertSurface(fontSurface, g.SDL_PIXELFORMAT_ARGB8888);
SDL_Surface* psurface = convertedSurface;
u32* surfacePixels = *psurface.pixels;

function ConvertFonts(u32* source, byte* fontchar256, u16* fontchar32) {
	// fontchar256: We convert to a 256x256 byte characterset, which contains 256 bytes for each character. The character is 16x16 bytes. Byte value 0 = background, value 255 = foreground.
	// fontchar32:  We convert to a 2*16 byte characterset, which contains 32 bytes for each character. The character is 2x16 bytes. The first 2 bytes contain the 16 bits of the first row.
	for (int c = 0; c < 256; c++) {
		int sourceRow = c / 16;
		int sourceCol = c % 16;
		for (int x = 0; x < 16; x++) {
			for (int y = 0; y < 16; y++) {
				int theIndex = (sourceRow * 16 * 16 * 16) + (sourceCol * 16) + (y * 16 * 16) + x;
				u32 pixel = source[theIndex];
				int pixelIsSet = 0;
				if ((pixel & 0x00ffffff) > 0)
					pixelIsSet = 1;
				else
					pixelIsSet = 0;
				if (pixelIsSet == 1)
					fontchar256[(c * 16 * 16) + (y * 16) + x] = 0xff;
				else
					fontchar256[(c * 16 * 16) + (y * 16) + x] = 0;

				fontchar32[(c * 16) + y] = fontchar32[(c * 16) + y] | (pixelIsSet << (15 - x));
			}
		}
	}
}
ConvertFonts(surfacePixels, g.[font256_p], g.[font32_p]);

sdl3.SDL_DestroySurface(fontSurface);
sdl3.SDL_DestroySurface(convertedSurface);


function FreeScreenBuffers() {
	cruntime.free(g.[font256_p]);
	cruntime.free(g.[font32_p]);
	cruntime.free(g.[screentext_p]);
	cruntime.free(g.[screentext_old_p]);
	cruntime.free(g.[screencolor_p]);
}

#linux asm procedures { %define PrintScreenStringDefined 1 }
#linux asm procedures { %define PrintScreenColorStringDefined 1 }

asm procedures {
PrintScreenString:
  push  rcx
  push  rdx
  push  r8
  push  r9
  push  r10
  push  r11
  mov   r8, rax              ; r8  = string ptr
  xor   r9, r9               ; r9  = index in string
  mov   r10, [screentext_p]
  mov   r11, [screen_cursor] ; r11 = current cursor
.loopChar:
  xor   eax, eax
  mov   al, [r8+r9]
  cmp   al, 0
  je    .end
  cmp   al, 0x0d
  je    .nextChar
  cmp   al, 0x0a
  jne   .notReturn
  mov   rax, r11
  xor   edx, edx
  mov   rcx, GC_SCREEN_TEXTCOLUMNS
  div   rcx
  sub   rcx, rdx             ; columns left on this line
  add   r11, rcx             ; start of the next line
  jmp   .nextChar
.notReturn:
  mov   [r10+r11], al
  inc   r11
.nextChar:
  inc   r9
  jmp   .loopChar
.end:
  mov   [screen_cursor], r11
  pop   r11
  pop   r10
  pop   r9
  pop   r8
  pop   rdx
  pop   rcx
  ret

PrintScreenColorString:
  push  rcx
  push  rdx
  push  r8
  push  r9
  push  r10
  push  r11
  push  r12
  push  r13
  push  r14
  mov   r13, r8              ; r13b = color
  mov   r8, rax              ; r8  = string ptr
  xor   r9, r9               ; r9  = index in string
  mov   r10, [screentext_p]
  mov   r14, [screentext_old_p]
  mov   r12, [screencolor_p]
  mov   r11, [screen_cursor] ; r11 = current cursor
.loopChar:
  xor   eax, eax
  mov   al, [r8+r9]
  cmp   al, 0
  je    .end
  cmp   al, 0x0d
  je    .nextChar
  cmp   al, 0x0a
  jne   .notReturn
  mov   rax, r11
  xor   edx, edx
  mov   rcx, GC_SCREEN_TEXTCOLUMNS
  div   rcx
  sub   rcx, rdx             ; columns left on this line
  add   r11, rcx             ; start of the next line
  jmp   .nextChar
.notReturn:
  mov   [r10+r11], al
  mov   byte [r14+r11], 0    ; force a redraw of this character
  mov   [r12+r11], r13b
  inc   r11
.nextChar:
  inc   r9
  jmp   .loopChar
.end:
  mov   [screen_cursor], r11
  pop   r14
  pop   r13
  pop   r12
  pop   r11
  pop   r10
  pop   r9
  pop   r8
  pop   rdx
  pop   rcx
  ret
}


function DrawTextLine(int lineNr) asm {
  push	rsi
  push	rdi
  push	r8
  push	r9
  push	r10
  push	r11
  push	r12
  push	r13
  push	r14
  push	r15
  push	rcx
  mov	rcx, [lineNr@DrawTextLine]

  mov	rax, rcx
  imul	rax, GC_SCREEN_TEXTCOLUMNS
  mov	rsi, [screentext_p]
  add	rsi, rax
  mov	r13, [screentext_old_p]
  add	r13, rax
  mov	r14, [screencolor_p]
  add	r14, rax

  mov	rax, rcx
  imul	rax, GC_FONT_HEIGHT * GC_SCREEN_LINESIZE
  mov	rdi, [pixels_screen_p]
  add	rdi, rax

  mov	rcx, 0
.column_loop:


  xor	eax, eax
  mov	al, [r14]
  and	al, 0fh
  mov	r15, ScreenColorPalette
  mov	r11d, [r15+rax*4]	; r11d = color of pixel

  xor	eax, eax
  mov	al, [r14]
  and	al, 0f0h
  shr	al, 4
  mov	r12d, [r15+rax*4]	; r12d = color of no-pixel


  mov	r8, [font32_p]

  xor	eax, eax
  mov	al, [rsi]			; rsi = screentext1

  xor	edx, edx
  mov	dl, [r13]			; r13 = screentext1_old

  cmp	al, dl
  je	.next_column
  mov	[r13], al			; store the different character in the screentext1_old

  shl	rax, 5				; each character is 32 bytes
  add	r8, rax

  mov	rdx, rdi

  mov	r9, 0
.char_row_loop:
  mov	r10, 0
  xor	eax, eax
  mov	ax, [r8]			; all bits of the line in ax
.char_loop:
  shl	ax, 1
  jc	.bitSet
  mov	[rdi+r10*4], r12d
  jmp	.next_char_pixel
.bitSet:
  mov	[rdi+r10*4], r11d
.next_char_pixel:
  inc	r10
  cmp	r10, 16
  jne	.char_loop

  add	rdi, GC_SCREEN_LINESIZE
  add	r8, 2
  inc	r9
  cmp	r9, 16
  jne	.char_row_loop

  mov	rdi, rdx

.next_column:
  add	rdi, 16 * 4
  inc	rsi
  inc	r13
  inc	r14
  inc	rcx
  cmp	rcx, GC_SCREEN_TEXTCOLUMNS
  jne	.column_loop

  pop	rcx
  pop	r15
  pop	r14
  pop	r13
  pop	r12
  pop	r11
  pop	r10
  pop	r9
  pop	r8
  pop	rdi
  pop	rsi
}

function ScreenDrawTextLines() {
	for (textY in 0 ..< SCREEN_TEXTROWS)
		DrawTextLine(textY);
}
