# Makefile Converter

Windows 11 Fluent Design 스타일의 Makefile 와일드카드 변환 도구입니다.

## 개요

프로젝트의 `*/src/Makefile` 파일에서 와일드카드 패턴(`= *.ext`)을 GNU Make의 `$(wildcard)` 함수 형식(`= $(wildcard *.ext)`)으로 자동 변환합니다.

### 변환 예시

```makefile
# 변환 전
SOURCES = *.c
HEADERS = *.h

# 변환 후
SOURCES = $(wildcard *.c)
HEADERS = $(wildcard *.h)
```

## 주요 기능

- ✨ **Windows 11 Fluent Design**: Mica 배경, 라운드 코너 등 현대적인 UI
- 🔄 **자동 재귀 변환**: 하위 폴더의 모든 `src/Makefile` 처리
- ⌨️ **키보드 단축키**: `Ctrl+O` (폴더 선택), `Enter` (변환)
- 📊 **실시간 피드백**: 진행 상태 및 변환 결과 통계
- 🐍 **Python CLI 지원**: 레거시 Python 스크립트 포함

## 요구사항

- Windows 10 1809 (Build 17763) 이상
- .NET 8.0 SDK (개발용) / 런타임 (실행용)

## 빌드 및 실행

### 빠른 시작 (권장)

**빌드 및 실행:**
```powershell
.\build.ps1  # 또는 build.bat
```

**실행만:**
```powershell
.\run.ps1    # 또는 run.bat
```

### 수동 빌드

```powershell
dotnet restore
dotnet build src/MakefileConverter.csproj -p:Platform=x64 -c Release
```

⚠️ **중요**: WinUI 3은 AnyCPU를 지원하지 않으므로 **반드시** `-p:Platform=x64` (또는 x86, ARM64) 지정 필요

### 릴리스 패키징

```powershell
.\publish.ps1  # x64, x86, ARM64 단일 실행 파일 생성
```

## 사용 방법

### WinUI 3 앱
1. 애플리케이션 실행
2. "폴더 선택" 버튼 클릭 또는 `Ctrl+O`
3. 프로젝트 루트 폴더 선택
4. "변환 시작" 버튼 클릭 또는 `Enter`

### Python CLI (레거시)
```bash
python converter.py [프로젝트_경로]  # CLI 모드
python converter.py                  # GUI 모드
```

## 프로젝트 구조

```
makefile-converter/
├── src/                    # WinUI 3 프로젝트
│   ├── MakefileConverter.csproj
│   ├── App.xaml / App.xaml.cs
│   ├── MainWindow.xaml / MainWindow.xaml.cs
│   └── Assets/
├── converter.py            # Python CLI/GUI (레거시)
├── build.ps1 / build.bat   # 빌드 스크립트
├── run.ps1 / run.bat       # 실행 스크립트
└── publish.ps1 / publish.bat  # 릴리스 패키징
```

## 기술 스택

- **.NET 8.0** - 최신 .NET 플랫폼
- **WinUI 3** (Windows App SDK 1.5) - Windows 11 네이티브 UI
- **C# 12** - 파일 스코프 네임스페이스, nullable 참조 타입
- **Python 3** - 레거시 CLI 지원

## 문제 해결

### 빌드 오류: "Platform neutral"
```powershell
# ✓ 올바른 방법
dotnet build src/MakefileConverter.csproj -p:Platform=x64

# ✗ 잘못된 방법 (AnyCPU 미지원)
dotnet build src/MakefileConverter.csproj
```

### 한글 깨짐
프로젝트는 UTF-8 BOM을 사용합니다. `.editorconfig`가 자동으로 설정을 관리합니다.

## 라이선스

MIT License
