# Quick Run Script for Makefile Converter
Write-Host "Starting Makefile Converter..." -ForegroundColor Yellow

$releasePath = "src\bin\x64\Release\net8.0-windows10.0.19041.0\MakefileConverter.exe"
$debugPath = "src\bin\x64\Debug\net8.0-windows10.0.19041.0\MakefileConverter.exe"

if (Test-Path $releasePath) {
    Write-Host "? Running Release build" -ForegroundColor Green
    Start-Process $releasePath
} elseif (Test-Path $debugPath) {
    Write-Host "? Release build not found. Running Debug build" -ForegroundColor Yellow
    Start-Process $debugPath
} else {
    Write-Host "? ERROR: Application not found" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please build the project first:" -ForegroundColor Yellow
    Write-Host "  .\build.ps1" -ForegroundColor Cyan
    Write-Host "or" -ForegroundColor Yellow
    Write-Host "  dotnet build src/MakefileConverter.csproj -p:Platform=x64" -ForegroundColor Cyan
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}
