; Inno Setup script for the Windows installer of Timer LiDUC.
;
; Built by .github/workflows/release.yml:
;   iscc /DAppVersion=0.1.1 /DSourceDir=<release folder> /DOutputDir=<dist> timer_liduc.iss
;
; SourceDir is the Flutter release folder (build\windows\x64\runner\Release),
; with the Visual C++ runtime DLLs copied next to the executable.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir SourcePath + "\..\..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir SourcePath + "\..\..\dist"
#endif

#define AppName "Timer LiDUC"
#define AppExe "timer_debate.exe"

[Setup]
; Never change AppId: Windows uses it to recognise updates of the same app.
AppId={{8F3C2B1A-6D4E-4F7A-9B2C-1E5D7A9C3F21}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=lordyhas
AppPublisherURL=https://github.com/lordyhas/timer_debate
AppSupportURL=https://github.com/lordyhas/timer_debate/issues
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
; Installs for the current user without admin rights; the dialog lets the
; user choose an install for all users instead.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutputDir}
OutputBaseFilename=timer-liduc-v{#AppVersion}-windows-setup
SetupIconFile={#SourcePath}\..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
