@echo off
echo ====================================
echo Makefile Converter - Build Script
echo ====================================
echo.

echo [1/3] Restoring NuGet packages...
dotnet restore
if %errorlevel% neq 0 (
    echo ERROR: Failed to restore packages
    pause
    exit /b %errorlevel%
)
echo.

echo [2/3] Building for x64 platform...
dotnet build src/MakefileConverter.csproj -p:Platform=x64 -c Release
if %errorlevel% neq 0 (
    echo ERROR: Build failed
    pause
    exit /b %errorlevel%
)
echo.

echo [3/3] Build completed successfully!
echo.
echo Output: src\bin\x64\Release\net8.0-windows10.0.19041.0\MakefileConverter.exe
echo.

choice /C YN /M "Do you want to run the application now?"
if %errorlevel% equ 1 (
    echo.
    echo Starting Makefile Converter...
    start "" "src\bin\x64\Release\net8.0-windows10.0.19041.0\MakefileConverter.exe"
)

pause
