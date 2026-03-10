#define MyAppName "ClipFoundry VPN"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "ClipFoundry"
#define MyAppExeName "country_switch_ui.exe"

[Setup]
AppId={{34CF1DE5-75C9-47DE-801D-C3542799C340}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\ClipFoundryVPN\CountrySwitch
DefaultGroupName=ClipFoundryVPN

; IMPORTANT: le setup final sort dans installers (même dossier que ce .iss)
OutputDir={#SourcePath}
OutputBaseFileName=ClipFoundryVPN_CountrySwitch_Setup

Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "Créer une icône sur le bureau"; GroupDescription: "Raccourcis:"; Flags: unchecked

[Files]
; 1) App Flutter complète
Source: "{#SourcePath}\..\app_dist\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

; 2) VPN_BASE dans ProgramData (machine)
Source: "{#SourcePath}\..\vpn_base\*"; DestDir: "{commonappdata}\ClipFoundryVPN\VPN_BASE"; Flags: ignoreversion recursesubdirs createallsubdirs

; 3) WireGuard installer dans TEMP
Source: "{#SourcePath}\wireguard-installer.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{tmp}\wireguard-installer.exe"; Parameters: "/install /quiet"; StatusMsg: "Installation de WireGuard..."; Flags: runhidden waituntilterminated
Filename: "{app}\{#MyAppExeName}"; Description: "Lancer {#MyAppName}"; Flags: nowait postinstall skipifsilent