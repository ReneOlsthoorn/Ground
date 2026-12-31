@echo off

rem  *** stockfish-windows-x86-64-avx2.exe ***  This is the worlds best Chess engine.
set THEFILE="stockfish.zip"
if exist %THEFILE% (
  echo File %THEFILE% already exists. Skipping download.
) else (
  echo Downloading %THEFILE%...
  curl -L -o %THEFILE% "https://github.com/official-stockfish/Stockfish/releases/download/sf_19/stockfish-windows-x86-64-universal.zip"
  rem linux version: https://github.com/official-stockfish/Stockfish/releases/download/sf_19/stockfish-linux-x86-64-universal.tar.gz
)
tar -xf %THEFILE%
move stockfish\stockfish-windows-x86-64-universal.exe stockfish.exe
rmdir /s /q stockfish

