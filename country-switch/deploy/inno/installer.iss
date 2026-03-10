#define MyAppName "ClipFoundry CountrySwitch"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "ClipFoundry"
#define MyAppExeName "country_switch_ui.exe"

[Setup]
AppId={{7D8D4E34-4BFA-4F50-9B79-CLIPFOUNDRY-CW}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\ClipFoundry\CountrySwitch
DefaultGroupName=ClipFoundry CountrySwitch
OutputDir=..\release
OutputBaseFilename=ClipFoundry_CountrySwitch_Setup_v{#MyAppVersion}
Compression=lzma
SolidCompression=yes
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin
DisableProgramGroupPage=yes

[Files]
Source: "..\dist\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\assets_base\*"; DestDir: "{app}\base"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\wireguard\WireGuard-installer.exe"; DestDir: "{tmp}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\ClipFoundry CountrySwitch"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\ClipFoundry CountrySwitch"; Filename: "{app}\{#MyAppExeName}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Lancer CountrySwitch"; Flags: nowait postinstall skipifsilent

[Code]
function IsWireGuardInstalled(): Boolean;
begin
  Result := DirExists(ExpandConstant('{pf}\WireGuard')) or DirExists(ExpandConstant('{pf32}\WireGuard'));
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
begin
  if (CurStep = ssInstall) then begin
    if not IsWireGuardInstalled() then begin
      MsgBox('WireGuard non installé. Installation automatique...', mbInformation, MB_OK);
      Exec(ExpandConstant('{tmp}\WireGuard-installer.exe'), '/install /quiet', '', SW_SHOW, ewWaitUntilTerminated, ResultCode);
    end;
  end;
end;
