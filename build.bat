@echo off
REM Sui Unity SDK Build Script for Windows
REM Batch file wrapper to simplify building for different platforms

setlocal enabledelayedexpansion

set "PROJECT_PATH=%~dp0"
set "UNITY_VERSION=2022.3.16f1"
set "BUILD_DIR=%PROJECT_PATH%Build"

:main
if "%1"=="" (
    call :print_usage
    exit /b 0
)

if "%1"=="webgl" (
    call :check_unity
    call :create_build_dir
    call :run_build "WebGL" "BuildWebGL" "WebGL"
    exit /b !ERRORLEVEL!
)

if "%1"=="windows" (
    call :check_unity
    call :create_build_dir
    call :run_build "Windows" "BuildWindows" "StandaloneWindows64"
    exit /b !ERRORLEVEL!
)

if "%1"=="macos" (
    call :check_unity
    call :create_build_dir
    call :run_build "macOS" "BuildMac" "StandaloneOSX"
    exit /b !ERRORLEVEL!
)

if "%1"=="linux" (
    call :check_unity
    call :create_build_dir
    call :run_build "Linux" "BuildLinux" "StandaloneLinux64"
    exit /b !ERRORLEVEL!
)

if "%1"=="android" (
    call :check_unity
    call :create_build_dir
    call :run_build "Android" "BuildAndroid" "Android"
    exit /b !ERRORLEVEL!
)

if "%1"=="ios" (
    call :check_unity
    call :create_build_dir
    call :run_build "iOS" "BuildiOS" "iOS"
    exit /b !ERRORLEVEL!
)

if "%1"=="help" (
    call :print_usage
    exit /b 0
)

echo Error: Unknown target: %1
call :print_usage
exit /b 1

:print_usage
echo.
echo ========== Sui Unity SDK Build Script ==========
echo.
echo Usage: build.bat [target]
echo.
echo Targets:
echo   webgl       - Build for WebGL (recommended for testing)
echo   windows     - Build for Windows 64-bit standalone
echo   macos       - Build for macOS standalone
echo   linux       - Build for Linux 64-bit standalone
echo   android     - Build for Android
echo   ios         - Build for iOS
echo   help        - Show this help message
echo.
echo Examples:
echo   build.bat webgl
echo   build.bat windows
echo   build.bat android
echo.
echo Requirements:
echo   - Unity %UNITY_VERSION%+ installed and in PATH
echo   - Project path: %PROJECT_PATH%
echo   - Output: %BUILD_DIR%
echo.
echo ================================================
exit /b 0

:check_unity
where unity >nul 2>&1
if errorlevel 1 (
    echo Error: Unity not found in PATH
    echo Please install Unity %UNITY_VERSION% or add it to your PATH
    exit /b 1
)
echo [OK] Unity found
exit /b 0

:create_build_dir
if not exist "%BUILD_DIR%" (
    mkdir "%BUILD_DIR%"
)
echo [OK] Build directory ready: %BUILD_DIR%
exit /b 0

:run_build
setlocal
set "TARGET_NAME=%~1"
set "METHOD=%~2"
set "BUILD_TARGET=%~3"

echo.
echo ========== Building for %TARGET_NAME% ==========
echo.
echo Command: unity -projectPath "%PROJECT_PATH%" -buildTarget %BUILD_TARGET% -executeMethod BuildScript::%METHOD% -quit -batchmode -nographics
echo.

unity -projectPath "%PROJECT_PATH%" -buildTarget %BUILD_TARGET% -executeMethod BuildScript::%METHOD% -quit -batchmode -nographics

if errorlevel 1 (
    echo.
    echo [FAILED] Build failed!
    if exist "%BUILD_DIR%\build_log.txt" (
        echo.
        echo Last 50 lines of build log:
        powershell -Command "Get-Content '%BUILD_DIR%\build_log.txt' | Select-Object -Last 50"
    )
    endlocal
    exit /b 1
) else (
    echo.
    echo [OK] Build succeeded!
    endlocal
    exit /b 0
)

endlocal
exit /b 0
