@echo off


rem This .bat file is for loading the Windows DLLs.
rem MSYS2 packages can be found using: https://packages.msys2.org/packages


rem  *** FASM2 ***
set THEFILE="fasm2.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://flatassembler.net/fasm2.zip"
)
mkdir fasm2
tar -xf %THEFILE% -C fasm2

rem  *** SDL3.dll ***
set THEFILE="SDL3-win32-x64.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://github.com/libsdl-org/SDL/releases/download/release-3.4.0/SDL3-3.4.0-win32-x64.zip"
)
tar -xf %THEFILE% SDL3.dll


rem  *** SDL3_image.dll ***
set THEFILE="SDL3_image-win32-x64.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://github.com/libsdl-org/SDL_image/releases/download/release-3.2.4/SDL3_image-3.2.4-win32-x64.zip"
)
tar -xf %THEFILE% SDL3_image.dll


rem  *** raylib ***
set THEFILE="raylib-6.0.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://github.com/raysan5/raylib/releases/download/6.0/raylib-6.0_win64_msvc16.zip"
)
tar -xf %THEFILE%
move raylib-6.0_win64_msvc16\lib\raylib.dll .
rmdir /s /q raylib-6.0_win64_msvc16


rem  *** libcurl-x64.dll ***  Needed for the ConnectFour example
set THEFILE="curl-win64-mingw.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://curl.se/windows/dl-8.19.0_6/curl-8.19.0_6-win64-mingw.zip"
)
tar -xf %THEFILE%
move curl-8.19.0_6-win64-mingw\bin\libcurl-x64.dll .
rmdir /s /q curl-8.19.0_6-win64-mingw


rem  *** zstd.exe decompresser ***  Needed to decompress mikmod and other MSYS2 packages
set THEFILE="zstd-win64.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://github.com/meta/zstd/releases/download/v1.5.7/zstd-v1.5.7-win64.zip"
)
tar -xf %THEFILE%
move zstd-v1.5.7-win64\zstd.exe .
rmdir /s /q zstd-v1.5.7-win64


rem  *** libmikmod-3.dll ***  Needed to play Amiga Soundtracker files
set THEFILE="libmikmod.tar.zst"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://mirror.msys2.org/mingw/mingw64/mingw-w64-x86_64-libmikmod-3.3.13-1-any.pkg.tar.zst"
)
zstd.exe -df %THEFILE%
mkdir libmikmod
tar -xf libmikmod.tar -C libmikmod
move libmikmod\mingw64\bin\libmikmod-3.dll .
rmdir /s /q libmikmod
del /Q /F libmikmod.tar


rem  *** SDL3_mixer.dll ***  Needed to play Amiga Soundtracker files
set THEFILE="sdl3-mixer.tar.zst"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://mirror.msys2.org/mingw/mingw64/mingw-w64-x86_64-sdl3-mixer-3.2.4-1-any.pkg.tar.zst"
)
zstd.exe -df %THEFILE%
mkdir sdl3-mixer
tar -xf sdl3-mixer.tar -C sdl3-mixer
move sdl3-mixer\mingw64\bin\SDL3_mixer.dll .
rmdir /s /q sdl3-mixer
del /Q /F sdl3-mixer.tar


rem  *** libxmp.dll ***  Needed to play Amiga Soundtracker files
set THEFILE="libxmp.tar.zst"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://mirror.msys2.org/mingw/mingw64/mingw-w64-x86_64-libxmp-4.7.4-1-any.pkg.tar.zst"
)
zstd.exe -df %THEFILE%
mkdir libxmp
tar -xf libxmp.tar -C libxmp
move libxmp\mingw64\bin\libxmp.dll .
rmdir /s /q libxmp
del /Q /F libxmp.tar


rem  *** libcglm-0.dll ***  3d matrix
set THEFILE="libcglm.tar.zst"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://mirror.msys2.org/mingw/mingw64/mingw-w64-x86_64-cglm-0.9.6-1-any.pkg.tar.zst"
)
zstd.exe -df %THEFILE%
mkdir libcglm
tar -xf libcglm.tar -C libcglm
move libcglm\mingw64\bin\libcglm-0.dll .
rmdir /s /q libcglm
del /Q /F libcglm.tar


rem  *** libbox2d.dll ***
set THEFILE="libbox2d.tar.zst"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://mirror.msys2.org/mingw/ucrt64/mingw-w64-ucrt-x86_64-box2d-3.2.0-1-any.pkg.tar.zst"
)
zstd.exe -df %THEFILE%
mkdir libbox2d
tar -xf libbox2d.tar -C libbox2d
move libbox2d\ucrt64\bin\libbox2d.dll .
rmdir /s /q libbox2d
del /Q /F libbox2d.tar


rem  *** libgcc.dll (needed for box2d) ***
set THEFILE="libgcc.tar.zst"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://mirror.msys2.org/mingw/mingw64/mingw-w64-x86_64-libgcc-16.2.0-7-any.pkg.tar.zst"
)
zstd.exe -df %THEFILE%
mkdir libgcc
tar -xf libgcc.tar -C libgcc
move libgcc\mingw64\bin\libgcc_s_seh-1.dll .
rmdir /s /q libgcc
del /Q /F libgcc.tar


rem  *** libwinpthread.dll (needed for box2d) ***
set THEFILE="libwinpthread.tar.zst"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://mirror.msys2.org/mingw/mingw64/mingw-w64-x86_64-libwinpthread-14.0.0.r598.ge3d18511f-1-any.pkg.tar.zst"
)
zstd.exe -df %THEFILE%
mkdir libwinpthread
tar -xf libwinpthread.tar -C libwinpthread
move libwinpthread\mingw64\bin\libwinpthread-1.dll .
rmdir /s /q libwinpthread
del /Q /F libwinpthread.tar


rem  *** stockfish-windows-x86-64-avx2.exe ***  This is the worlds best Chess engine.
set THEFILE="stockfish.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://github.com/official-stockfish/Stockfish/releases/download/sf_19/stockfish-windows-x86-64-universal.zip"
)
tar -xf %THEFILE%
move stockfish\stockfish-windows-x86-64-universal.exe stockfish.exe
rmdir /s /q stockfish

