@echo off
REM UG Free Net - Quick Build Script for Windows
REM Double-click this file to build the app

echo ================================
echo   UG Free Net - Build Script
echo ================================
echo.

REM Check Flutter
echo Checking Flutter installation...
flutter --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Flutter not found!
    echo Please install Flutter from: https://flutter.dev
    pause
    exit /b 1
)
echo Flutter found!
echo.

REM Get dependencies
echo Installing dependencies...
call flutter pub get
if errorlevel 1 (
    echo ERROR: Failed to install dependencies
    pause
    exit /b 1
)
echo Dependencies installed!
echo.

REM Clean
echo Cleaning previous builds...
call flutter clean
echo Clean complete!
echo.

REM Build menu
echo What do you want to build?
echo   1) Debug APK (fast, for testing)
echo   2) Release APK (optimized, for distribution)
echo.
set /p choice="Enter your choice (1 or 2): "

if "%choice%"=="1" (
    echo.
    echo Building Debug APK...
    call flutter build apk --debug
    set APK_PATH=build\app\outputs\flutter-apk\app-debug.apk
) else if "%choice%"=="2" (
    if not exist "android\key.properties" (
        echo.
        echo WARNING: No signing key configured!
        echo The APK will be signed with debug key.
        echo For production, set up signing - see DEPLOYMENT.md
        echo.
        set /p continue="Continue with debug signing? (y/n): "
        if not "!continue!"=="y" (
            echo Build cancelled.
            pause
            exit /b 0
        )
    )
    echo.
    echo Building Release APK...
    call flutter build apk --release
    set APK_PATH=build\app\outputs\flutter-apk\app-release.apk
) else (
    echo Invalid choice!
    pause
    exit /b 1
)

echo.
echo ================================
echo   Build Successful!
echo ================================
echo.
echo APK Location: %APK_PATH%
echo.

REM Show file size
dir "%APK_PATH%" | find "app-"
echo.

echo Next steps:
echo   1. Test the APK on your Android device
echo   2. Share with friends
echo   3. Upload to Telegram/Google Drive
echo.
echo Tusimye! Keep hustling!
echo.

pause
