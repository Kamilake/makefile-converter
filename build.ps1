# Makefile Converter - Build Script
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "Makefile Converter - Build Script" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Restore
Write-Host "[1/3] Restoring NuGet packages..." -ForegroundColor Yellow
dotnet restore
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to restore packages" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit $LASTEXITCODE
}
Write-Host "? Restore completed" -ForegroundColor Green
Write-Host ""

# Step 2: Build
Write-Host "[2/3] Building for x64 platform..." -ForegroundColor Yellow
dotnet build src/MakefileConverter.csproj -p:Platform=x64 -c Release
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Build failed" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit $LASTEXITCODE
}
Write-Host "? Build completed" -ForegroundColor Green
Write-Host ""

# Step 3: Success
Write-Host "[3/3] Build completed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Output: " -NoNewline
Write-Host "src\bin\x64\Release\net8.0-windows10.0.19041.0\MakefileConverter.exe" -ForegroundColor Cyan
Write-Host ""

# Run automatically
Write-Host "Starting Makefile Converter..." -ForegroundColor Yellow
Start-Process "src\bin\x64\Release\net8.0-windows10.0.19041.0\MakefileConverter.exe"
