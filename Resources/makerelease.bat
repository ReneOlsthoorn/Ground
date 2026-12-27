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


call :compileExample 3d_sdl3.g
call :compileExample bertus_sdl3.g
call :compileExample box2d_tennis_sdl3.g
call :compileExample bugs_sdl3.g
call :compileExample connect4_sdl3.g
call :compileExample cpu_fireworks_sdl3.g
call :compileExample electronic_life.g
call :compileExample fire_sdl3.g
call :compileExample game_of_life_sdl3.g
call :compileExample gpu_circles_raylib.g
call :compileExample gpu_fireworks_raylib.g
call :compileExample gpu_spiral_raylib.g
call :compileExample gpu_tempotypen.g
call :compileExample hello_world.g
call :compileExample hexacubes_sdl3.g
call :compileExample high_noon_sdl3.g
call :compileExample jump_sdl3.g
call :compileExample memory_sdl3.g
call :compileExample mode7_optimized1_sdl3.g
call :compileExample mode7_optimized2_sdl3.g
call :compileExample mode7_sdl3.g
call :compileExample plasma_non_colorcycling_sdl3.g
call :compileExample plasma_sdl3.g
call :compileExample racer_sdl3.g
call :compileExample raylib_cosmic.g
call :compileExample raylib_cube.g
call :compileExample raylib_fireball.g
call :compileExample raylib_intercircles.g
call :compileExample raylib_intro.g
call :compileExample raylib_loga.g
call :compileExample raylib_octahedralis.g
call :compileExample raylib_plasma.g
call :compileExample raylib_quantum.g
call :compileExample raylib_rubbercube.g
call :compileExample raylib_slitscan.g
call :compileExample raylib_starfall.g
call :compileExample raylib_sunsprite.g
call :compileExample raylib_water.g
call :compileExample raylib_zoom.g
call :compileExample smoothscroller.g
call :compileExample snake_sdl3.g
call :compileExample snippet_circles_sdl3.g
call :compileExample snippet_fern_sdl3.g
call :compileExample snippet_spiral_sdl3.g
call :compileExample snippet_squares_sdl3.g
call :compileExample star_taste_sdl3.g
call :compileExample sudoku.g
call :compileExample tetrus_sdl3.g
call :compileExample trackerplayer.g
call :compileExample unittests.g
call :compileExample win32_chess.g
call :compileExample win32_screengrab.g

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
