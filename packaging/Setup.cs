using System;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Media.Imaging;
using Microsoft.Win32;
using Forms = System.Windows.Forms;

[assembly:AssemblyTitle("moJoJo Setup")]
[assembly:AssemblyCompany("ZHEEZL")]
[assembly:AssemblyProduct("moJoJo")]

internal sealed class Setup {
    static readonly Assembly Resources = Assembly.GetExecutingAssembly();
    static readonly string Previous = Registry.GetValue(@"HKEY_CURRENT_USER\Software\ZHEEZL\moJoJo", "InstallDir", null) as string;
    static readonly string DefaultDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs", "moJoJo");
    static readonly string Log = Path.Combine(Path.GetTempPath(), "moJoJo-" + Guid.NewGuid().ToString("N") + ".log");
    string folder = String.IsNullOrWhiteSpace(Previous) ? DefaultDir : Previous.TrimEnd('\\');
    bool ru = CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "ru";
    bool busy, done;
    Window window;
    int result = 1602;

    static bool Running(string target) {
        foreach (var process in Process.GetProcessesByName("moJoJo")) {
            using (process) {
                try {
                    if (String.Equals(process.MainModule.FileName, Path.Combine(target,"moJoJo.exe"),StringComparison.OrdinalIgnoreCase)) return true;
                } catch (InvalidOperationException) {} catch (System.ComponentModel.Win32Exception) {}
            }
        }
        return false;
    }

    static int Install(string directory, bool? desktop) {
        if (Running(directory)) return 1618;
        string file = Path.Combine(Path.GetTempPath(), "moJoJo-" + Guid.NewGuid().ToString("N") + ".msi");
        try {
            using (var input = Resources.GetManifestResourceStream("payload.msi"))
            using (var output = new FileStream(file, FileMode.CreateNew, FileAccess.Write, FileShare.None)) input.CopyTo(output);
            string args = "/i \"" + file + "\" /qn /norestart /L*v \"" + Log + "\" INSTALLFOLDER=\"" +
                directory.TrimEnd('\\') + "\" MSIRESTARTMANAGERCONTROL=Disable";
            if (desktop.HasValue) args += " CREATE_DESKTOP=" + (desktop.Value ? "1" : "0");
            var info = new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, "msiexec.exe"),args) { UseShellExecute=false, CreateNoWindow=true };
            using (var process = Process.Start(info)) {
                process.WaitForExit();
                return process.ExitCode;
            }
        } finally {
            try { File.Delete(file); } catch (IOException) {} catch (UnauthorizedAccessException) {}
        }
    }

    T Find<T>(string name) where T : class { return (T)window.FindName(name); }
    Button ButtonOf(string name) { return Find<Button>(name); }
    string L(string english,string russian) { return ru ? russian : english; }
    void Labels() {
        bool existing = File.Exists(Path.Combine(folder,"moJoJo.exe"));
        window.Title = L("moJoJo Setup","Установка moJoJo");
        ButtonOf("Lang").Content = ru ? "English" : "Русский";
        ButtonOf("CloseButton").ToolTip = L("Close","Закрыть");
        Find<TextBlock>("Heading").Text = done ? L("moJoJo is ready","moJoJo готов к работе") :
            busy ? L("Installing moJoJo…","Устанавливаем moJoJo…") :
            existing ? L("Update moJoJo","Обновление moJoJo") : L("Install moJoJo","Установка moJoJo");
        Find<TextBlock>("Intro").Text = done ? L("Open moJoJo from the Start menu. To run Mojo programs, select your SDK in Settings.",
            "Запускайте moJoJo из меню «Пуск». Чтобы выполнять программы на Mojo, выберите SDK в настройках.") :
            busy ? L("Installing the editor, debugger and fonts for your account.","Устанавливаем редактор, отладчик и шрифты для вашей учётной записи.") :
            L("For your Windows account only. Your projects and preferences are preserved. Install the Mojo SDK separately.",
            "Только для вашей учётной записи. Проекты и настройки сохранятся. SDK Mojo устанавливается отдельно.");
        Find<TextBlock>("FolderLabel").Text = L("Install location","Папка установки");
        Find<TextBlock>("Folder").Text = folder;
        Find<TextBlock>("Folder").ToolTip = folder;
        ButtonOf("Browse").Content = L("Browse…","Обзор…");
        Find<CheckBox>("Desktop").Content = L("Create a desktop shortcut","Создать ярлык на рабочем столе");
        Find<CheckBox>("Launch").Content = L("Launch moJoJo after installation","Запустить moJoJo после установки");
        ButtonOf("Cancel").Content = L("Cancel","Отмена");
        ButtonOf("Next").Content = done ? L("Finish","Готово") : busy ? L("Installing…","Установка…") :
            existing ? L("Update","Обновить") : L("Install","Установить");
        Find<FrameworkElement>("Options").Visibility = busy || done ? Visibility.Collapsed : Visibility.Visible;
        Find<ProgressBar>("Progress").Visibility = busy ? Visibility.Visible : Visibility.Collapsed;
        ButtonOf("Cancel").Visibility = busy || done ? Visibility.Collapsed : Visibility.Visible;
        ButtonOf("CloseButton").IsEnabled = ButtonOf("Next").IsEnabled = !busy;
    }

    async void Proceed(object sender, RoutedEventArgs e) {
        if (busy) return;
        var notice = Find<TextBlock>("Notice");
        if (done) {
            if (Find<CheckBox>("Launch").IsChecked == true && result == 0) {
                try { Process.Start(new ProcessStartInfo(Path.Combine(folder,"moJoJo.exe")) { WorkingDirectory=folder, UseShellExecute=false }); }
                catch (Exception ex) { notice.Text=ex.Message; Find<CheckBox>("Launch").IsChecked=false; return; }
            }
            window.Close();
            return;
        }
        busy=true;
        notice.Text="";
        Labels();
        try {
            bool? desktop = Find<CheckBox>("Desktop").IsChecked;
            result = await Task.Run(() => Install(folder,desktop));
            done = result == 0 || result == 3010;
            if (result == 3010) notice.Text=L("Restart Windows to finish the update.","Для завершения обновления перезапустите Windows.");
            else if (result == 1618) notice.Text=L("Close the installed moJoJo and wait for other installations to finish.","Закройте установленный moJoJo и дождитесь завершения других установок.");
            else if (!done) notice.Text=L("Installation failed. Code ","Ошибка установки. Код ") + result + " · " + Log;
        } catch (Exception ex) {
            notice.Text=ex.Message;
            result=1603;
        }
        busy=false;
        Labels();
    }

    int Show() {
        using (var input=Resources.GetManifestResourceStream("Setup.xaml")) window=(Window)XamlReader.Load(input);
        using (var input=Resources.GetManifestResourceStream("logo.png")) {
            var image=BitmapFrame.Create(input,BitmapCreateOptions.None,BitmapCacheOption.OnLoad);
            Find<Image>("Logo").Source=image;
            window.Icon=image;
        }
        var version = Resources.GetName().Version;
        Find<TextBlock>("Build").Text = String.Format("{0}.{1:00}.{2}",version.Major,version.Minor,version.Build);
        Find<CheckBox>("Desktop").IsChecked=File.Exists(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory),"moJoJo.lnk"));
        ButtonOf("Browse").IsEnabled=String.IsNullOrWhiteSpace(Previous);
        ButtonOf("Browse").Click += delegate {
            using (var picker=new Forms.FolderBrowserDialog()) {
                picker.Description=L("Choose a parent folder for moJoJo","Выберите каталог для папки moJoJo");
                picker.SelectedPath=Path.GetDirectoryName(folder);
                if (picker.ShowDialog()==Forms.DialogResult.OK) {
                    folder=picker.SelectedPath;
                    if(!String.Equals(Path.GetFileName(folder),"moJoJo",StringComparison.OrdinalIgnoreCase)) folder=Path.Combine(folder,"moJoJo");
                    Labels();
                }
            }
        };
        ButtonOf("Lang").Click += delegate { ru=!ru; Labels(); };
        ButtonOf("Next").Click += Proceed;
        ButtonOf("Cancel").Click += delegate { window.Close(); };
        ButtonOf("CloseButton").Click += delegate { window.Close(); };
        Find<FrameworkElement>("Grip").MouseLeftButtonDown += delegate { window.DragMove(); };
        window.KeyDown += (s,e) => { if(e.Key==Key.Escape && !busy) window.Close(); };
        window.Closing += (s,e) => { e.Cancel=busy; };
        Labels();
        window.ShowDialog();
        return result;
    }

    [STAThread] static int Main(string[] args) {
        bool quiet = Array.Exists(args,x=>String.Equals(x,"/quiet",StringComparison.OrdinalIgnoreCase));
        try {
            var wizard=new Setup();
            if (quiet) return Install(wizard.folder, Array.Exists(args,x=>String.Equals(x,"/desktop",StringComparison.OrdinalIgnoreCase)) ? (bool?)true : null);
            return wizard.Show();
        } catch (Exception ex) {
            if (!quiet) MessageBox.Show(ex.Message,"moJoJo Setup",MessageBoxButton.OK,MessageBoxImage.Error);
            return 1603;
        }
    }
}
