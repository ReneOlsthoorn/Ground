
KERNEL32_INVALID_HANDLE_VALUE equ -1
KERNEL32_STD_INPUT_HANDLE equ -10
KERNEL32_STD_OUTPUT_HANDLE equ -11
KERNEL32_STD_ERROR_HANDLE equ -12

extern kernel32@GetStdHandle
extern kernel32@GetProcessHeap
extern kernel32@GetModuleFileNameA
extern kernel32@ExitProcess
extern kernel32@WriteFile
extern kernel32@ReadFile
extern kernel32@CreateThread
extern kernel32@ExitThread

extern msvcrt@sprintf
extern msvcrt@scanf
extern msvcrt@fgets
extern msvcrt@fopen
extern msvcrt@fseek
extern msvcrt@ftell
extern msvcrt@fread
extern msvcrt@fclose
extern msvcrt@strcmp
