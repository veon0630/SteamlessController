; Simplified Chinese distribution based on Dylan Deverill's v1.25 installer.
; Build inputs and provenance are documented in build-zh-CN.md.
#define Product "SteamlessController 简体中文版"
#define MainExe "SteamlessController.exe"
#define Driver "ViGEmBus_1.22.0_x64_x86_arm64.exe"
#define Home "https://github.com/veon0630/SteamlessController"
#define Payload "build\zh-CN\"
#if GetStringFileInfo("..\" + Payload + MainExe, "FileVersion") != "1.25"
  #error Wrong application version. Build the localized v1.25 binary first.
#endif

[Setup]
AppId={{9B49A320-8501-4310-A56E-CFD7526AC21E}
AppName={#Product}
AppVersion=1.25 R2
AppPublisher=veon0630（非官方汉化）
AppPublisherURL={#Home}/tree/zh-CN
AppUpdatesURL={#Home}/releases
AppSupportURL={#Home}/tree/zh-CN
VersionInfoVersion=1.25.0.2
VersionInfoDescription=SteamlessController 简体中文安装程序（非官方）
AppMutex=SteamlessController_SingleInstance
DefaultDirName={autopf}\SteamlessController-zh-CN
DisableDirPage=yes
UsePreviousAppDir=no
DisableProgramGroupPage=yes
DisableWelcomePage=no
PrivilegesRequired=admin
MinVersion=10.0
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
UninstallDisplayIcon={app}\{#MainExe}
SourceDir=..
OutputDir=build\zh-CN-output
OutputBaseFilename=SteamlessController-1.25-zh-CN-r2-Setup
SetupIconFile=resources\SteamControllerON.ico
WizardStyle=modern
SolidCompression=yes

[Languages]
Name: "zhCN"; MessagesFile: "{#Payload}ChineseSimplified.isl"

[Messages]
WelcomeLabel1=安装 SteamlessController 简体中文版
WelcomeLabel2=本程序可让 2026 款 Steam 手柄在非 Steam 游戏中模拟 Xbox 或 PlayStation 手柄。%n%n安装时会注册按需运行的设备切换助手，检测并按需安装 ViGEmBus 驱动。如果缺少 WebView2，安装程序会联网从微软下载运行时。%n%n中文版与英文版共用按键和游戏配置。请先从系统托盘退出已运行的版本。
SetupAppRunningError=SteamlessController 正在运行。请先保存按键设置，右键任务栏通知区域的手柄图标，选择“退出”或“Exit”，再点击“确定”。
UninstallAppRunningError=请先从任务栏通知区域退出 SteamlessController，再点击“确定”继续卸载。
FinishedLabel=安装完成。启动后请在任务栏通知区域查找手柄图标。右键单击可选择控制模式，双击可自定义按键。

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#Payload}{#MainExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Payload}SteamlessDeviceCycle.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Payload}ViGEmBusProbe.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Payload}msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Payload}vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Payload}vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Payload}licenses\*.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "{#Payload}guide.txt"; DestName: "安装和使用说明.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Payload}{#Driver}"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "{#Payload}MicrosoftEdgeWebview2Setup.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{autoprograms}\{#Product}"; Filename: "{app}\{#MainExe}"
Name: "{autoprograms}\SteamlessController 使用说明"; Filename: "{app}\安装和使用说明.txt"
Name: "{autodesktop}\{#Product}"; Filename: "{app}\{#MainExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MainExe}"; Description: "启动 SteamlessController 简体中文版"; Flags: nowait postinstall skipifsilent runasoriginaluser
Filename: "{app}\安装和使用说明.txt"; Description: "查看安装和使用说明"; Flags: shellexec nowait postinstall skipifsilent unchecked runasoriginaluser

[Code]
const
  WebViewKey = 'Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}';
  RunKey = 'Software\Microsoft\Windows\CurrentVersion\Run';

var
  Warnings: String;

procedure CurPageChanged(CurPageID: Integer);
begin
  if (CurPageID = wpFinished) and (Warnings <> '') then
    WizardForm.FinishedLabel.Caption := '主程序已安装。部分组件需要处理，详情请查看安装和使用说明。';
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  // Keep the elevated helper under Program Files, even with a /DIR override.
  if CompareText(ExpandConstant('{app}'), ExpandConstant('{autopf}\SteamlessController-zh-CN')) <> 0 then
    Result := '请使用默认安装目录，以便安全地注册设备切换助手。';
end;

function HasWebView(Root: Integer): Boolean;
var
  Version: String;
begin
  Result := RegQueryStringValue(Root, WebViewKey, 'pv', Version) and
            (Trim(Version) <> '') and (Trim(Version) <> '0.0.0.0');
end;

function WebViewReady(): Boolean;
begin
  Result := HasWebView(HKLM32) or HasWebView(HKCU);
end;

function RunTool(Path, Params: String): Integer;
var
  Code: Integer;
begin
  if Exec(ExpandConstant(Path), Params, '', SW_HIDE, ewWaitUntilTerminated, Code) then
    Result := Code
  else
    Result := -1;
  Log(Path + ' ' + Params + ' -> ' + IntToStr(Result));
end;

procedure CurStepChanged(Step: TSetupStep);
var
  Probe, DriverResult: Integer;
begin
  if Step <> ssPostInstall then Exit;
  Warnings := '';
  WizardForm.StatusLabel.Caption := '正在检查虚拟手柄驱动…';
  Probe := RunTool('{app}\ViGEmBusProbe.exe', '');
  if Probe = 1 then
  begin
    WizardForm.StatusLabel.Caption := '正在安装 ViGEmBus 虚拟手柄驱动…';
    DriverResult := RunTool('{tmp}\{#Driver}', '/qn /norestart');
    if DriverResult = 3010 then
      Warnings := Warnings + '请重启电脑以完成驱动安装。' + #13#10;
    Probe := RunTool('{app}\ViGEmBusProbe.exe', '');
  end;
  if Probe = 1 then
    Warnings := Warnings + '未检测到虚拟手柄驱动。请按使用说明修复 ViGEmBus。' + #13#10
  else if Probe <> 0 then
    Warnings := Warnings + '驱动检测工具未能正常运行，请重新安装中文版。' + #13#10;

  WizardForm.StatusLabel.Caption := '正在注册手柄设备切换助手…';
  if RunTool('{app}\SteamlessDeviceCycle.exe', '--register') <> 0 then
    Warnings := Warnings + '设备切换助手注册失败。请检查 Windows 任务计划程序，或完全退出 Steam 后使用模拟。' + #13#10;

  if not WebViewReady() then
  begin
    WizardForm.StatusLabel.Caption := '正在联网安装自定义按键所需的 WebView2 运行时…';
    RunTool('{tmp}\MicrosoftEdgeWebview2Setup.exe', '/silent /install');
    if not WebViewReady() then
      Warnings := Warnings + '未检测到 WebView2。请联网后按使用说明安装，否则无法打开自定义按键窗口。' + #13#10;
  end;
  if Warnings <> '' then
  begin
    Log(Warnings);
    if not WizardSilent() then MsgBox(Warnings, mbInformation, MB_OK);
  end;
end;

// Both editions use one task name and one startup entry. Leave them alone
// when they have since been redirected to another copy of the application.
function OwnsCycleTask(): Boolean;
var
  Service, Folder, Task, Action: Variant;
  Command: String;
begin
  Result := False;
  try
    Service := CreateOleObject('Schedule.Service');
    Service.Connect();
    Folder := Service.GetFolder('\');
    Task := Folder.GetTask('SteamlessControllerDeviceCycle');
    Action := Task.Definition.Actions.Item(1);
    Command := Action.Path;
    Result := CompareText(RemoveQuotes(Command), ExpandConstant('{app}\SteamlessDeviceCycle.exe')) = 0;
  except
    Log('Cycle task unavailable: ' + GetExceptionMessage);
  end;
end;

procedure CurUninstallStepChanged(Step: TUninstallStep);
var
  Command: String;
begin
  if Step <> usUninstall then Exit;
  if OwnsCycleTask() then
    RunTool('{app}\SteamlessDeviceCycle.exe', '--unregister');
  if RegQueryStringValue(HKCU, RunKey, 'SteamlessController', Command) then
    if CompareText(RemoveQuotes(Command), ExpandConstant('{app}\{#MainExe}')) = 0 then
      RegDeleteValue(HKCU, RunKey, 'SteamlessController');
end;
