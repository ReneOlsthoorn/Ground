
INVALID_HANDLE_VALUE equ -1
STD_INPUT_HANDLE equ -10
STD_OUTPUT_HANDLE equ -11
STD_ERROR_HANDLE equ -12

extern kernel32@GetStdHandle
extern kernel32@GetProcessHeap
extern kernel32@GetModuleFileNameA
extern kernel32@ExitProcess
extern kernel32@WriteFile
extern kernel32@ReadFile
extern kernel32@CreateThread
extern kernel32@ExitThread
