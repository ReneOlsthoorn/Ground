@echo off

del /Q /F curl-win64-mingw.zip
del /Q /F fasm2.zip
del /Q /F libcurl-x64.dll
del /Q /F libbox2d.tar.zst
del /Q /F libcglm.tar.zst
del /Q /F libgcc.tar.zst
del /Q /F libwinpthread.tar.zst
del /Q /F libxmp.tar.zst
del /Q /F load.bat
del /Q /F raylib-6.2.zip
del /Q /F SDL3_image-win32-x64.zip
del /Q /F SDL3-win32-x64.zip
del /Q /F sdl3-mixer.tar.zst
del /Q /F stockfish.zip
del /Q /F zstd.exe
del /Q /F zstd-win64.zip


call :compileExample bertus.g
call :compileExample racer.g
call :compileExample pinball.g
call :compileExample high_noon.g
call :compileExample jump.g
call :compileExample tempotypen.g
call :compileExample bugs.g
call :compileExample tetrus.g
call :compileExample memory.g
call :compileExample connect4.g
call :compileExample game_of_life.g
call :compileExample snake.g
call :compileExample cpu_fire.g
call :compileExample cpu_fireworks.g
call :compileExample cpu_plasma.g
call :compileExample cpu_plasma_ncycle.g
call :compileExample gpu_circles.g
call :compileExample gpu_fireworks.g
call :compileExample gpu_spiral.g
call :compileExample hexacubes.g
call :compileExample amiga_balls.g
call :compileExample amiga_trackerplayer.g
call :compileExample amiga_electronic_life.g
call :compileExample star_taste.g
call :compileExample raylib_cube.g
call :compileExample raylib_fireball.g
call :compileExample raylib_intercircles.g
call :compileExample raylib_intro.g
call :compileExample raylib_loga.g
call :compileExample raylib_octahedralis.g
call :compileExample raylib_plasma.g
call :compileExample raylib_rubbercube.g
call :compileExample raylib_slitscan.g
call :compileExample raylib_starfall.g
call :compileExample raylib_sunsprite.g
call :compileExample raylib_water.g
call :compileExample raylib_zoom.g
call :compileExample snippet_circles_sdl3.g
call :compileExample snippet_spiral_sdl3.g
call :compileExample snippet_mode7_sdl3.g
call :compileExample snippet_mode7_o1_sdl3.g
call :compileExample snippet_mode7_o2_sdl3.g
call :compileExample snippet_box2d_sdl3.g
call :compileExample snippet_fern_sdl3.g
call :compileExample snippet_squares_sdl3.g
call :compileExample sudoku_solver.g
call :compileExample retrovm_smoothscroller.g
call :compileExample win32_screengrab.g
call :compileExample win32_chess.g
call :compileExample unittests.g

del /Q /F GroundCompiler.pdb
del /Q /F GroundCompiler.deps.json

rem removing chess related files
rmdir /Q /S chessgames
rmdir /Q /S image\chess
del /Q /F image\connect4_board.png
del /Q /F image\connect4_p1.png
del /Q /F image\connect4_p2.png
rmdir /Q /S misc
del /Q /F chess.exe
del /Q /F stockfish.exe

goto :eof

:compileExample
GroundCompiler.exe %1
del /Q /F %1.asm
goto :eof
