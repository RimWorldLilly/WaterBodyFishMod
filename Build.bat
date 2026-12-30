@echo off
setlocal
cd /d "%~dp0"

rem Resolve RimWorld from the environment override or the standard Mods\<ModName> location.
set "GAME_DIR=%RIMWORLD_DIR%"
if not defined GAME_DIR set "GAME_DIR=..\.."
for %%I in ("%GAME_DIR%") do set "GAME_DIR=%%~fI"

rem Respect a custom Harmony DLL path; otherwise resolve the RimWorld 1.7 Workshop copy.
if not defined HARMONY_DLL set "HARMONY_DLL=%GAME_DIR%\..\..\workshop\content\294100\2009463077\1.7\Assemblies\0Harmony.dll"
for %%I in ("%HARMONY_DLL%") do set "HARMONY_DLL=%%~fI"

where dotnet >nul 2>&1
if errorlevel 1 (
    echo ERROR: .NET SDK 10 is required.
    exit /b 1
)

dotnet --list-sdks | findstr /R /C:"^10\." >nul
if errorlevel 1 (
    echo ERROR: .NET SDK 10 was not found.
    exit /b 1
)

if not exist "%GAME_DIR%\Assembly-CSharp.dll" (
    echo ERROR: Assembly-CSharp.dll not found: "%GAME_DIR%\Assembly-CSharp.dll"
    exit /b 1
)
if not exist "%GAME_DIR%\UnityStubs.dll" (
    echo ERROR: UnityStubs.dll not found: "%GAME_DIR%\UnityStubs.dll"
    exit /b 1
)
if not exist "%HARMONY_DLL%" (
    echo ERROR: 0Harmony.dll not found: "%HARMONY_DLL%"
    exit /b 1
)
if not exist "%~dp0Source\WaterBodyFishMod.csproj" (
    echo ERROR: Source project was not found.
    exit /b 1
)

dotnet build "%~dp0Source\WaterBodyFishMod.csproj" --configuration Release --nologo /p:GameDir="%GAME_DIR%" /p:HarmonyDll="%HARMONY_DLL%"
set "BUILD_EXIT_CODE=%ERRORLEVEL%"

if "%BUILD_EXIT_CODE%"=="0" (
    echo.
    echo Build succeeded: "%~dp0Assemblies\WaterBodyFishMod.dll"
) else (
    echo Build failed with exit code %BUILD_EXIT_CODE%.
)

exit /b %BUILD_EXIT_CODE%
