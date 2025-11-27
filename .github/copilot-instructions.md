# Makefile Converter - AI Agent Instructions

## Project Overview
A dual-implementation Makefile converter: legacy Python/tkinter (`converter.py`) and modern WinUI 3 C# app. Both convert wildcard patterns in Makefiles from `= *.ext` to `= $(wildcard *.ext)`.

**Primary focus**: WinUI 3 app (`src/`) - Windows 11 Fluent Design, modern .NET 8.0

## Architecture

### Core Conversion Logic
- **Pattern**: Searches `*/src/Makefile` recursively, transforms `=\s*\*.\w+` → `= $(wildcard *.ext)`
- **Implementation**: Identical regex logic in both versions
  - Python: `converter.py` lines 8-23 (sync)
  - C#: `MainWindow.xaml.cs` `ModifyMakefiles()` method (async Task)
- **Skip condition**: Patterns already containing "wildcard" are ignored

### WinUI 3 App Structure
- **Single window app**: `App.xaml.cs` launches `MainWindow`, no navigation framework
- **UI pattern**: Card-based layout with `InfoBar` for feedback, `ProgressRing` for async operations
- **Window initialization**: Custom title bar via `ExtendsContentIntoTitleBar`, Mica background (Windows 11)
- **File picking**: Uses `Windows.Storage.Pickers.FolderPicker` with Win32 interop (`WindowNative.GetWindowHandle`)

## Critical Build Requirements

### Platform Specification (NON-NEGOTIABLE)
**WinUI 3 does NOT support AnyCPU**. All builds MUST specify platform:
```powershell
# ✓ Correct
dotnet build src/MakefileConverter.csproj -p:Platform=x64 -c Release

# ✗ Wrong - will fail
dotnet build src/MakefileConverter.csproj
```

### Quick Build/Run Workflow
1. **Build**: `.\build.ps1` (auto-restores, builds x64 Release, offers to run)
2. **Run**: `.\run.ps1` (auto-detects Release/Debug, provides helpful errors)
3. **Manual**: Always include `-p:Platform=x64` (or x86, ARM64)

### Project Configuration Details
- **Target**: `net8.0-windows10.0.19041.0` (Windows 10 1809+)
- **Dependencies**: Windows App SDK 1.5 (self-contained via `WindowsAppSDKSelfContained`)
- **Platforms**: x86, x64, ARM64 defined in `.csproj`
- **Default platform**: x64 (set in PropertyGroup when unspecified)

## Development Patterns

### Encoding Standards
**All source files MUST use UTF-8 BOM** for Korean text rendering. Enforced via `.editorconfig`:
- XAML, C#, PowerShell, Markdown → UTF-8 BOM
- If Korean characters break, re-save with BOM:
  ```powershell
  [System.IO.File]::WriteAllText($path, $content, [System.Text.UTF8Encoding]::new($true))
  ```

### Async/UI Responsiveness
- File operations run on background thread: `await Task.Run(() => ModifyMakefiles(path))`
- UI state pattern: Disable buttons → Show ProgressRing → Re-enable on complete/error
- Keyboard shortcuts: `Ctrl+O` (browse), `Enter` (convert) - defined in XAML `KeyboardAccelerator`

### Error Handling & Feedback
- Use `InfoBar` with severity levels: Success, Warning, Error, Informational
- Return counts from operations (e.g., `filesModified`) for user feedback
- Wrap operations in try/catch, show `ex.Message` in InfoBar

## File Locations & Naming

### Key Files
- **C# UI logic**: `src/MainWindow.xaml.cs` - 120 lines, single class
- **XAML layout**: `src/MainWindow.xaml` - Card-based Grid with StackPanels
- **Legacy Python**: `converter.py` - 40 lines, tkinter GUI or CLI mode
- **Build scripts**: `build.ps1` (full build), `run.ps1` (quick launch)

### Output Paths
- **Release**: `src\bin\x64\Release\net8.0-windows10.0.19041.0\MakefileConverter.exe`
- **Debug**: Same path with `Debug` instead of `Release`

## Testing & Debugging

### Manual Testing
Create test structure: `test-project/src/Makefile` with patterns like `SOURCES = *.c`

### Common Issues
1. **Build fails with "ProcessorArchitecture neutral"**: Add `-p:Platform=x64`
2. **Korean text garbled**: Check UTF-8 BOM encoding (use provided PowerShell snippet)
3. **App doesn't start**: Verify .NET 8.0 runtime installed (self-contained build should work without)

## Code Style Conventions

### C# Specifics
- **Nullable reference types enabled**: Use `?` for nullable fields (`string? _selectedPath`)
- **File-scoped namespaces**: `namespace MakefileConverter;` (C# 10+)
- **Pattern matching**: Not heavily used; prefer explicit null checks for clarity

### XAML Patterns
- **ThemeResource brushes**: Use semantic colors (`CardBackgroundFillColorDefaultBrush`, `TextFillColorSecondaryBrush`)
- **Spacing over Margin**: Prefer `<StackPanel Spacing="16">` over individual margins
- **No data binding**: Direct event handlers (`Click="BrowseButton_Click"`) - simple app doesn't need MVVM

## Python Legacy Version
Simple CLI/GUI hybrid:
```bash
python converter.py [directory]  # CLI mode
python converter.py              # GUI mode (tkinter)
```
Identical conversion logic but synchronous. Maintained for cross-platform compatibility.

## Documentation
- `README.md`: User-facing quick start, build instructions, troubleshooting (Korean)
