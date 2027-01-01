
; HARDCODED LIBRARY FUNCTIONS

; Volatile registers: rax, rcx, rdx, r8-r11.  Other registers rbx, rsi, rdi, rbp, rsp, r12-r15 must be restored when returning.
; Extra storage in function?  push rbp;  mov rbp, rsp;  sub rsp, 8h;  mov [rbp-8h], rcx;  ...   mov rsp, rbp;  pop rbp;  ret;


%define value@_f_BitValue@gc rbp+G_PARAMETER1
%define bitnr@_f_BitValue@gc rbp+G_PARAMETER2
_f_BitValue@gc:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [value@_f_BitValue@gc]
  mov   rcx, qword [bitnr@_f_BitValue@gc]
  shr	rax, cl
  and	rax, 1
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_2_PARAM


_f_input_int@gc:
  push  rbp
  lea	rcx, [scanf_int_read]
  lea	rdx, [scanf_int_result]
  sub   rsp, 0x20
  call  [msvcrt@scanf]
  add   rsp, 0x20
  mov   rax, [scanf_int_result]
  pop   rbp
  ret   G_STACKSPACE_0_PARAM      ; no parameters pushes the lexical parent frame on the stack, and the class instance (which is null in this case)


_f_input_string@gc:
  push  rbp
  lea	rcx, [scanf_string_read]
  lea	rdx, [tmpCharSpace]
  sub   rsp, 0x20
  call  [msvcrt@scanf]
  add   rsp, 0x20
  mov   rax, tmpCharSpace
  pop   rbp
  ret   G_STACKSPACE_0_PARAM

  
_f_strlen@gc:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [rbp+G_PARAMETER1]
  xor	ecx, ecx
.loop:
  mov   dl, [rax + rcx]
  test  dl, dl
  je    .done
  inc   rcx
  jmp   .loop
.done:
  mov	rax, rcx
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_1_PARAM        ; 1 parameter will result in 32 bytes on the stack. 1=lexical parent, 2=class instance, 3=parameter1, 4=fastcall filler


_f_cstr_len@gc:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [rbp+G_PARAMETER1]
  xor	ecx, ecx
.loop:
  mov   dl, [rax + rcx]
  test  dl, dl
  je    .done
  inc   rcx
  jmp   .loop
.done:
  mov	rax, rcx
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_1_PARAM        ; 1 parameter will result in 32 bytes on the stack. 1=lexical parent, 2=class instance, 3=parameter1, 4=fastcall filler


_f_cstr_linelen@gc:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [rbp+G_PARAMETER1]
  xor	ecx, ecx
.loop:
  mov   dl, [rax + rcx]
  test  dl, dl
  je    .done
  cmp	dl, 0x0a
  je	.done
  inc   rcx
  jmp   .loop
.done:
  mov	rax, rcx
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_1_PARAM        ; 1 parameter will result in 32 bytes on the stack. 1=lexical parent, 2=class instance, 3=parameter1, 4=fastcall filler


_f_cstr_convert@gc:
  push  rbp
  mov   rbp, rsp
  sub	rsp, 256
  lea	rax, [rsp]
  push  rax
  push  rsi
  push  rdi
  push  rcx

  mov	rdi, rax

  mov   rcx, qword [rbp+G_PARAMETER2]
  inc	rcx			; include the ending zero.
  mov	rsi, qword [rbp+G_PARAMETER1]
  cld
  rep	movsb			; copy string 1
  mov	byte [rdi], 0

  pop   rcx
  pop   rdi
  pop   rsi
  pop   rax
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_2_PARAM


_f_println:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [rbp+G_PARAMETER1]
%ifdef PrintScreenStringDefined
  call	PrintScreenString
%endif
  lea	rax, [carriage_return_bytes]
%ifdef PrintScreenStringDefined
  call	PrintScreenString
%endif
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_1_PARAM        ; 1 parameter will result in 32 bytes on the stack. 1=lexical parent, 2=class instance, 3=parameter1, 4=fastcall filler


_f_print:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [rbp+G_PARAMETER1]
%ifdef PrintScreenStringDefined
  call	PrintScreenString
%endif
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_1_PARAM


_f_colorprint:
  push  rbp
  mov   rbp, rsp
  push	r8
  mov   rax, qword [rbp+G_PARAMETER2]
  mov   r8, qword [rbp+G_PARAMETER1]
%ifdef PrintScreenColorStringDefined
  call	PrintScreenColorString
%endif
  pop	r8
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_2_PARAM


_f_assert:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [rbp+G_PARAMETER1]
  cmp	rax, 0
  jnz	.assert_correct
  mov   rax, qword [rbp+G_PARAMETER2]
  mov	rcx, 10
  call	PrintNumber
  lea	rax, [assert_errormessage]
%ifdef PrintScreenStringDefined
  call	PrintScreenString
%endif
  mov   rbp, [main_rbp]
  mov   rsp, [main_rbp]
  jmp	assert_exitpoint
.assert_correct:
  mov   rsp, rbp
  pop   rbp
  ret   G_STACKSPACE_2_PARAM        ; 1 parameter will result in 32 bytes on the stack. 1=lexical parent, 2=class instance, 3=parameter1, 4=fastcall filler


%define intvalue@_f_chr$ rbp+G_PARAMETER1
_f_chr$:
  push  rbp
  mov   rbp, rsp
  sub	rsp, 8		; 2 bytes needed, but we align 8 it
  lea	rax, [rsp]
  mov   rdx, qword [intvalue@_f_chr$]
  mov   byte [rax], dl
  mov   byte [rax+1], 0
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


%define value@_f_val8 rbp+G_PARAMETER1
_f_val8@gc:
  push  rbp
  mov   rbp, rsp
  mov   rax, qword [value@_f_val8]
  mov	rax, [rax]
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


%define value@_f_hex2$@gc rbp+G_PARAMETER1
_f_hex2$@gc:
  push  rbp
  mov   rbp, rsp
  sub	rsp, 8     ; we need 3 bytes, but we align 8
  lea	rax, [rsp]
  mov	rcx, rax

  push	rdx
  push  r8
  mov   r8, qword [value@_f_hex2$@gc]

  mov	dl, r8b
  shr	dl, 4
  mov	dh, dl
  mov	dl, r8b
  and	dl, 0x0f

  cmp	dl, 9
  jbe	.low_digit
  add	dl, 7
.low_digit:
  add	dl, '0'

  cmp	dh, 9
  jbe	.high_digit
  add	dh, 7
.high_digit:
  add	dh, '0'

  mov   byte [rax], dh
  mov   byte [rax+1], dl
  mov   byte [rax+2], 0
  pop	r8
  pop	rdx

  mov   rax, rcx
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


_f_hex$@gc:
  push  rbp
  mov   rbp, rsp
  mov   rcx, qword [rbp+G_PARAMETER2]
  add   rcx, 1		; one extra for the trailing zero

  mov	rdx, rcx
  and	dx, 0xfff0	; align to 16
  add	rdx, 16

  sub	rsp, rdx
  lea	rax, [rsp]	; This is now the string pointer
  mov	rcx, rax

  push  rcx
  push  rdx
  push  rdi

  mov   rcx, qword [rbp+G_PARAMETER2]
  lea   rdi, [rax+rcx]
  mov   byte [rdi], 0		;set the string terminator
  mov   rax, qword [rbp+G_PARAMETER1]

.convert_loop:
  mov   rdx, rax
  and   rdx, 0x0f           ; isolate lowest 4 bits
  add   dl, '0'
  cmp   dl, '9'
  jbe   .no_letter
  add   dl, 'a'-'9'-1		; 'a' to 'f'
.no_letter:
  dec   rdi
  mov   [rdi], dl
  shr   rax, 4				; bring next nibble to lowest position
  loop	.convert_loop

  pop	rdi
  pop	rdx
  pop	rcx

  mov   rax, rcx
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_2_PARAM



%define filename@_f_ReadAllText@gc rbp+G_PARAMETER1
_f_ReadAllText@gc:
  push  rbp
  mov   rbp, rsp
  push  r11
  push  r12
  push  r13
  push  r14
  push  r15
  mov   rax, qword [filename@_f_ReadAllText@gc]
  mov   rcx, rax
  lea   rdx, [readalltext_openmode]
  sub   rsp, 50h
  call  [msvcrt@fopen]
  mov   r12, rax     ; r12 = FILE*
  mov   rcx, r12     ; p1 = FILE*
  mov   rdx, 0       ; p2 = offset = 0
  mov   r8, 2        ; p3 = SEEK_END        ;SEEK_SET=0,SEEK_CUR=1,SEEK_END=2
  call  [msvcrt@fseek]

  mov   rcx, r12     ; p1 = FILE*
  call  [msvcrt@ftell]
  mov   r13, rax     ; r13 = size

  mov   rcx, r12     ; p1 = FILE*
  mov   rdx, 0       ; p2 = offset = 0
  mov   r8, 0        ; p3 = SEEK_SET        ;SEEK_SET=0,SEEK_CUR=1,SEEK_END=2
  call  [msvcrt@fseek]

  mov   rcx, r13
  add   rcx, 1       ; Add trailing zero...

  mov	r14, rsp
  sub	rsp, 0x1000	 ; subtract 4k to create a distance, because else the stack gets destroyed by the fclose
  mov	r15, rcx
  add	r15, 0x10
  and	r15w, 0xfff0  ; remain with an 16-byte aligned stack
  sub	rsp, r15
  lea   r15, [rsp]

  mov   rcx, r15
  mov   rdx, r13
  mov   r8, 1
  mov   r9, r12
  call  [msvcrt@fread]

  mov   byte [r15+r13], 0  ; r13 = content length (trailing zero not included!)
  mov	rsp, r14
  mov   rcx, r12     ; p1 = FILE*
  call  [msvcrt@fclose]
  add   rsp, 50h
  mov   rax, r15

  pop   r15
  pop   r14
  pop   r13
  pop   r12
  pop   r11
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


%define stream@_f_fgets@msvcrt rbp+G_PARAMETER1
_f_fgets@msvcrt:
  push  rbp
  mov   rbp, rsp
  mov   r8, qword [stream@_f_fgets@msvcrt]
  lea   rcx, [tmpCharSpace]
  mov   rdx, 255
  sub   rsp, 30h
  call  [msvcrt@fgets]
  add   rsp, 30h
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


%define dest@_f_fill@gc rbp+G_PARAMETER1
%define size@_f_fill@gc rbp+G_PARAMETER2
%define value@_f_fill@gc rbp+G_PARAMETER3
_f_fill@gc:
  push  rbp
  mov   rbp, rsp
  push	rdi
  push  rcx

  mov   rdi, qword [dest@_f_fill@gc]
  mov   rcx, qword [size@_f_fill@gc]
  mov   rax, qword [value@_f_fill@gc]
  cld
  rep stosb	; please notice: a rep stosb is as fast as rep stosq since Haswell (4770). Rep movsb uses 256-bit operations internally.

  pop	rcx
  pop   rdi
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_3_PARAM


%define dest@_f_rectfill@gc rbp+G_PARAMETER1
%define width@_f_rectfill@gc rbp+G_PARAMETER2
%define height@_f_rectfill@gc rbp+G_PARAMETER3
%define linesize@_f_rectfill@gc rbp+G_PARAMETER4
%define value@_f_rectfill@gc rbp+G_PARAMETER5
_f_rectfill@gc:
  push  rbp
  mov   rbp, rsp
  push	r8
  push  r9
  push  r10
  push  rdi
  push  rcx
  push  rdx
  cld

  mov	r8, qword [height@_f_rectfill@gc]
  mov	r9, qword [linesize@_f_rectfill@gc]
  mov	r10, qword [width@_f_rectfill@gc]
  mov   rdi, qword [dest@_f_rectfill@gc]
  mov   rax, qword [value@_f_rectfill@gc]

  mov	r11, 0
.loopNext:
  mov   rcx, r10
  rep stosb	; please notice: a rep stosb is as fast as rep stosq since Haswell (4770). Rep movsb uses 256-bit operations internally.

  sub	rdi, r10
  add	rdi, r9
  add	r11, 1
  cmp	r11, r8
  jne	.loopNext

  pop	rdx
  pop   rcx
  pop   rdi
  pop   r10
  pop   r9
  pop   r8
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_5_PARAM


_f_bswap32@gc:
  push  rbp
  mov   rbp, rsp
  mov	rax, [rbp+G_PARAMETER1]
  bswap	eax
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


_f_copy@gc:
  push  rbp
  mov   rbp, rsp
  push	rsi
  push  rdi
  push  rdx
  push  rcx
  mov	rsi, [rbp+G_PARAMETER1]
  mov	rdi, [rbp+G_PARAMETER2]
  mov	rcx, [rbp+G_PARAMETER3]
  cld
  rep movsb
  pop	rcx
  pop   rdx
  pop   rdi
  pop   rsi
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_3_PARAM


_f_fill32@gc:
  push  rbp
  mov   rbp, rsp
  push	rdi
  push	rcx
  mov   rdi, [rbp+G_PARAMETER1]
  mov   rcx, [rbp+G_PARAMETER2]
  mov   eax, [rbp+G_PARAMETER3]
  cld
  rep stosd	; please notice: a rep stosb is as fast as rep stosq since Haswell (4770). Rep movsb uses 256-bit operations internally.
  pop	rcx
  pop	rdi
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_3_PARAM


_f_abs@gc:
  push  rbp
  mov   rbp, rsp
  mov   rax, [rbp+G_PARAMETER1]
  test	rax, rax
  js	.isNeg
  jmp	.exitAbs
.isNeg:
  neg	rax
.exitAbs:
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


_f_max@gc:
  push  rbp
  mov   rbp, rsp
  push	rdx
  mov   rax, [rbp+G_PARAMETER1]
  mov   rdx,  [rbp+G_PARAMETER2]
  cmp	rax, rdx
  jge	.exitMax
  mov	rax, rdx
.exitMax:
  pop	rdx
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


_f_min@gc:
  push  rbp
  mov   rbp, rsp
  push	rdx
  mov   rax, [rbp+G_PARAMETER1]
  mov   rdx,  [rbp+G_PARAMETER2]
  cmp	rax, rdx
  jle	.exitMin
  mov	rax, rdx
.exitMin:
  pop	rdx
  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM


_f_sqrt@gc:
  push  rbp
  mov   rbp, rsp

  sub   rsp, 8
  movq  qword [rsp], xmm1

  movq  xmm1, qword [rbp+G_PARAMETER1]
  sqrtsd xmm0, xmm1

  movq  xmm1, qword [rsp]

  mov   rsp, rbp
  pop   rbp
  retn  G_STACKSPACE_1_PARAM

