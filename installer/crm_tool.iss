#ifndef MyAppVersion
  #define MyAppVersion "1.1.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\releases"
#endif

[Setup]
; Stable AppId ensures future Setup EXEs upgrade cleanly in-place over existing installs.
AppId={{7E8A4F12-9C3B-4D6A-B5E1-2F9C8A7D6E10}
AppName=CRM TOOL
AppVersion={#MyAppVersion}
AppVerName=CRM TOOL v{#MyAppVersion}
AppPublisher=CRM TOOL
AppSupportURL=https://github.com/chetannn77/crm-tool-flutter-android
AppUpdatesURL=https://github.com/chetannn77/crm-tool-flutter-android/releases
DefaultDirName={autopf}\CRM TOOL
DefaultGroupName=CRM TOOL
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutputDir}
OutputBaseFilename=CRM-TOOL-Setup-v{#MyAppVersion}
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\CRM TOOL.exe
UninstallDisplayName=CRM TOOL
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
AppMutex=Local\CRM_TOOL_SINGLE_INSTANCE_V1_COM_CRMTOOL_APP
CloseApplications=yes
RestartApplications=yes
VersionInfoVersion={#MyAppVersion}.0
VersionInfoCompany=CRM TOOL
VersionInfoDescription=CRM TOOL Desktop Installer
VersionInfoProductName=CRM TOOL

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &Desktop shortcut"; GroupDescription: "Additional icons:"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\CRM TOOL"; Filename: "{app}\CRM TOOL.exe"; AppUserModelID: "com.crmtool.app.desktop"
Name: "{autodesktop}\CRM TOOL"; Filename: "{app}\CRM TOOL.exe"; Tasks: desktopicon; AppUserModelID: "com.crmtool.app.desktop"

[Run]
Filename: "{app}\CRM TOOL.exe"; Description: "Launch CRM TOOL"; Flags: nowait postinstall skipifsilent

; Note: User SQLite database and settings live in %APPDATA% (AppSupportDirectory),
; so upgrading or uninstalling never deletes customer data.
