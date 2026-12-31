@echo off

if not exist bin\Debug (
  mkdir bin\Debug
)

tar -xf Resources\GroundBuildToolsWin64.zip -C bin\Debug
tar -xf Resources\GroundResources.zip -C bin\Debug
copy Resources\loadWin64.bat bin\Debug\loadWin64.bat /Y
copy Resources\loadStockfishWin64.bat bin\Debug\loadStockfishWin64.bat /Y
copy Resources\makerelease.bat bin\Debug\makerelease.bat /Y

pushd bin\Debug
call loadWin64.bat
rem call loadStockfishWin64.bat
copy libbox2d.dll box2d.dll
copy libcglm-0.dll glm.dll
copy libxmp.dll xmp.dll
popd 

robocopy bin\Debug bin\Release /MIR /E

goto :eof
