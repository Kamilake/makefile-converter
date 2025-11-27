@echo off
echo Starting Makefile Converter...
start "" "src\bin\x64\Release\net8.0-windows10.0.19041.0\MakefileConverter.exe"
if %errorlevel% neq 0 (
    echo.
    echo WARNING: Release build not found. Trying Debug build...
    start "" "src\bin\x64\Debug\net8.0-windows10.0.19041.0\MakefileConverter.exe"
    if %errorlevel% neq 0 (
        echo.
        echo ERROR: Application not found. Please build the project first using build.bat
        pause
        exit /b 1
    )
)
