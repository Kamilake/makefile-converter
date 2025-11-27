# Makefile Converter - Publish Script (Self-Contained)
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Makefile Converter - Publish Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$ErrorActionPreference = "Stop"

# 설정
$projectPath = "src/MakefileConverter.csproj"
$publishDir = "publish"
$platforms = @("x64", "x86", "ARM64")

# bin/obj 폴더 정리 (SingleFile 빌드 문제 해결)
Write-Host "Cleaning bin and obj folders..." -ForegroundColor Yellow
if (Test-Path "src/bin") {
    Remove-Item -Path "src/bin" -Recurse -Force
}
if (Test-Path "src/obj") {
    Remove-Item -Path "src/obj" -Recurse -Force
}
Write-Host "✓ Cleaned build folders" -ForegroundColor Green
Write-Host ""

# 기존 publish 폴더 정리
if (Test-Path $publishDir) {
    Write-Host "Cleaning previous publish folder..." -ForegroundColor Yellow
    Remove-Item -Path $publishDir -Recurse -Force
}
New-Item -ItemType Directory -Path $publishDir | Out-Null
Write-Host "✓ Publish folder created" -ForegroundColor Green
Write-Host ""

# 각 플랫폼별로 빌드
foreach ($platform in $platforms) {
    Write-Host "[$platform] Publishing self-contained build..." -ForegroundColor Yellow
    
    $rid = "win-$($platform.ToLower())"
    $outputPath = "$publishDir/$platform"
    
    dotnet publish $projectPath `
        -c Release `
        -p:Platform=$platform `
        -r $rid `
        --self-contained true `
        -p:PublishSingleFile=true `
        -p:IncludeNativeLibrariesForSelfExtract=true `
        -p:EnableCompressionInSingleFile=true `
        -o $outputPath
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Failed to publish for $platform" -ForegroundColor Red
        exit $LASTEXITCODE
    }
    
    # EXE 파일만 복사 (단일 바이너리)
    $exeName = "MakefileConverter-$platform.exe"
    Write-Host "  Copying $exeName..." -ForegroundColor Gray
    Copy-Item "$outputPath\MakefileConverter.exe" -Destination "$publishDir\$exeName"
    
    Write-Host "✓ $platform completed" -ForegroundColor Green
    Write-Host ""
}

# 완료
Write-Host "========================================" -ForegroundColor Green
Write-Host "All platforms published successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Output directory: " -NoNewline
Write-Host "$publishDir\" -ForegroundColor Cyan
Write-Host ""
Write-Host "Available executables:" -ForegroundColor Yellow
foreach ($platform in $platforms) {
    $exePath = "$publishDir\MakefileConverter-$platform.exe"
    $size = [math]::Round((Get-Item $exePath).Length / 1MB, 2)
    Write-Host "  • MakefileConverter-$platform.exe ($size MB)" -ForegroundColor White
}
Write-Host ""
Write-Host "Single-file executables with embedded .NET runtime." -ForegroundColor Gray
Write-Host "No installation required - just run the EXE!" -ForegroundColor Gray
Write-Host ""
