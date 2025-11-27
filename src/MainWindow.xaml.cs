using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Windows.Storage;
using Windows.Storage.Pickers;
using System;
using System.IO;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using WinRT.Interop;

namespace MakefileConverter;

public sealed partial class MainWindow : Window
{
    private string? _selectedPath;

    public MainWindow()
    {
        this.InitializeComponent();
        Title = "Makefile Converter";
        
        ExtendsContentIntoTitleBar = true;
        SetTitleBar(AppTitleBar);
        
        // 창 크기 설정
        var appWindow = Microsoft.UI.Windowing.AppWindow.GetFromWindowId(
            Microsoft.UI.Win32Interop.GetWindowIdFromWindow(WindowNative.GetWindowHandle(this)));
        appWindow.Resize(new Windows.Graphics.SizeInt32(700, 830));
    }

    private async void BrowseButton_Click(object sender, RoutedEventArgs e)
    {
        var folderPicker = new FolderPicker();
        
        var hwnd = WindowNative.GetWindowHandle(this);
        InitializeWithWindow.Initialize(folderPicker, hwnd);
        
        folderPicker.SuggestedStartLocation = PickerLocationId.Desktop;
        folderPicker.FileTypeFilter.Add("*");
        
        var folder = await folderPicker.PickSingleFolderAsync();
        
        if (folder != null)
        {
            _selectedPath = folder.Path;
            PathTextBox.Text = folder.Path;
            StatusText.Text = "폴더가 선택되었습니다.";
            StatusInfoBar.Severity = InfoBarSeverity.Informational;
            StatusInfoBar.IsOpen = true;
        }
    }

    private async void ConvertButton_Click(object sender, RoutedEventArgs e)
    {
        if (string.IsNullOrEmpty(_selectedPath))
        {
            StatusText.Text = "먼저 폴더를 선택해주세요.";
            StatusInfoBar.Severity = InfoBarSeverity.Warning;
            StatusInfoBar.IsOpen = true;
            return;
        }

        ConvertButton.IsEnabled = false;
        BrowseButton.IsEnabled = false;
        ProgressRing.IsActive = true;
        ProgressRing.Visibility = Visibility.Visible;

        try
        {
            int filesModified = await Task.Run(() => ModifyMakefiles(_selectedPath));
            
            StatusText.Text = $"변환 완료! {filesModified}개의 Makefile이 수정되었습니다.";
            StatusInfoBar.Severity = InfoBarSeverity.Success;
            StatusInfoBar.IsOpen = true;
        }
        catch (Exception ex)
        {
            StatusText.Text = $"오류 발생: {ex.Message}";
            StatusInfoBar.Severity = InfoBarSeverity.Error;
            StatusInfoBar.IsOpen = true;
        }
        finally
        {
            ConvertButton.IsEnabled = true;
            BrowseButton.IsEnabled = true;
            ProgressRing.IsActive = false;
            ProgressRing.Visibility = Visibility.Collapsed;
        }
    }

    private int ModifyMakefiles(string dirPath)
    {
        int filesModified = 0;
        var wildcardPattern = new Regex(@"=\s*\*\.\w+");

        foreach (var directory in Directory.GetDirectories(dirPath, "*", SearchOption.AllDirectories))
        {
            if (Path.GetFileName(directory) == "src")
            {
                var makefilePath = Path.Combine(directory, "Makefile");
                
                if (File.Exists(makefilePath))
                {
                    var content = File.ReadAllText(makefilePath);
                    var matches = wildcardPattern.Matches(content);
                    
                    if (matches.Count > 0)
                    {
                        foreach (Match match in matches)
                        {
                            if (!match.Value.Contains("wildcard"))
                            {
                                var replacement = $"= $(wildcard {match.Value.Substring(1).Trim()})";
                                content = content.Replace(match.Value, replacement);
                            }
                        }
                        
                        File.WriteAllText(makefilePath, content);
                        filesModified++;
                    }
                }
            }
        }

        return filesModified;
    }
}
