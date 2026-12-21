#ifndef Stage
#error Stage must point to the verified payload
#endif
[Setup]
AppId={{3E788964-0A73-41B8-8C7C-7FF089C66652}
AppName=Fieldglass Beta
AppVersion=0.3.0-beta.3
VersionInfoVersion=0.3.0.3
AppVerName=Fieldglass 0.3.0 Beta 3
AppPublisher=Curran Gehring
AppPublisherURL=https://github.com/curran-gehring/fieldglass
DefaultDirName={localappdata}\FieldglassBeta
UsePreviousAppDir=no
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
MinVersion=10.0.19041
WizardStyle=modern
OutputBaseFilename=Fieldglass-0.3.0-beta.3-windows-x64-setup
Compression=lzma2/max
SolidCompression=yes
; The tools and model arrive as zip files from their publishers.
ArchiveExtraction=full
#ifdef Sign
SignTool=fgsign
SignedUninstaller=yes
#endif
UninstallDisplayIcon={app}\bin\rustyfiles.exe
UninstallFilesDir={app}\uninstall
CloseApplications=no
RestartApplications=no
AllowCancelDuringInstall=yes
SetupMutex=FieldglassBetaSetup
InfoBeforeFile=NOTICE.txt
[Files]
Source: "{#Stage}\bin\*"; DestDir: "{app}\bin"; Flags: ignoreversion
Source: "{#Stage}\licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "{#Stage}\crt\*.dll"; DestDir: "{app}\gemma2\runtime"; Flags: ignoreversion
Source: "{#Stage}\crt\*.dll"; DestDir: "{app}\bin\tools\poppler\bin"; Flags: ignoreversion
; Downloaded from their publishers at fixed versions; setup stops if a SHA-256 does not match.
; EmbeddingGemma 2 GGUF (Apache-2.0), pinned to a Hugging Face commit.
#define Gemma "https://huggingface.co/ggml-org/embeddinggemma-2-GGUF/resolve/6ea3e3a309d12a4779cfda98b8c19800d2d5da71"
Source: "{#Gemma}/embeddinggemma-2-Q8_0.gguf"; DestName: "embeddinggemma-2-Q8_0.gguf"; DestDir: "{app}\gemma2"; \
  Hash: "2188ac1deca4b77dffefd603c2776a9d76d9d74ec01841392982ebb840b09135"; ExternalSize: 309855456; Flags: external download ignoreversion
Source: "{#Gemma}/mmproj-embeddinggemma-2-Q8_0.gguf"; DestName: "mmproj-embeddinggemma-2-Q8_0.gguf"; DestDir: "{app}\gemma2"; \
  Hash: "0531309472a6bc6f4b146c3736eee7795ec9db1903c25490d3c937490cef6dd8"; ExternalSize: 554821056; Flags: external download ignoreversion
; llama.cpp b13435 CPU runtime (MIT). Only the server and its libraries are kept.
Source: "https://github.com/ggml-org/llama.cpp/releases/download/b13435/llama-b13435-bin-win-cpu-x64.zip"; DestName: "llama.zip"; DestDir: "{tmp}\llama"; \
  Hash: "370cb8d2d0c1735a5fb83eec6d4a6916f39566b9fbb864baee9f0d409b47189c"; ExternalSize: 27614131; Flags: external download extractarchive recursesubdirs ignoreversion deleteafterinstall
Source: "{tmp}\llama\llama-server.exe"; DestDir: "{app}\gemma2\runtime"; Flags: external ignoreversion
Source: "{tmp}\llama\*.dll"; DestDir: "{app}\gemma2\runtime"; Flags: external ignoreversion
Source: "{tmp}\llama\LICENSE-LLVM-OpenMP"; DestDir: "{app}\licenses"; DestName: "LLVM-OpenMP.txt"; Flags: external ignoreversion
; FFmpeg 8.1 essentials build by gyan.dev (GPLv3), from its GitHub release.
Source: "https://github.com/GyanD/codexffmpeg/releases/download/8.1/ffmpeg-8.1-essentials_build.zip"; DestName: "ffmpeg.zip"; DestDir: "{tmp}\ffmpeg"; \
  Hash: "8748283d821613d930b0e7be685aaa9df4ca6f0ad4d0c42fd02622b3623463c6"; ExternalSize: 108771139; Flags: external download extractarchive recursesubdirs ignoreversion deleteafterinstall
Source: "{tmp}\ffmpeg\ffmpeg-8.1-essentials_build\bin\ffmpeg.exe"; DestDir: "{app}\bin\tools\ffmpeg"; Flags: external ignoreversion
Source: "{tmp}\ffmpeg\ffmpeg-8.1-essentials_build\bin\ffprobe.exe"; DestDir: "{app}\bin\tools\ffmpeg"; Flags: external ignoreversion
Source: "{tmp}\ffmpeg\ffmpeg-8.1-essentials_build\LICENSE"; DestDir: "{app}\licenses"; DestName: "FFmpeg.txt"; Flags: external ignoreversion
; Poppler 25.07.0 Windows build (GPL), from oschwartz10612/poppler-windows. Its COPYING files are in share\poppler.
Source: "https://github.com/oschwartz10612/poppler-windows/releases/download/v25.07.0-0/Release-25.07.0-0.zip"; DestName: "poppler.zip"; DestDir: "{tmp}\poppler"; \
  Hash: "435e6265738470b7ae6498b8a298a4025bacb9349656207ef54d0f069687ce57"; ExternalSize: 16037650; Flags: external download extractarchive recursesubdirs ignoreversion deleteafterinstall
Source: "{tmp}\poppler\poppler-25.07.0\Library\bin\*.dll"; DestDir: "{app}\bin\tools\poppler\bin"; Flags: external ignoreversion
Source: "{tmp}\poppler\poppler-25.07.0\Library\bin\pdftotext.exe"; DestDir: "{app}\bin\tools\poppler\bin"; Flags: external ignoreversion
Source: "{tmp}\poppler\poppler-25.07.0\Library\bin\pdfimages.exe"; DestDir: "{app}\bin\tools\poppler\bin"; Flags: external ignoreversion
Source: "{tmp}\poppler\poppler-25.07.0\Library\bin\pdftoppm.exe"; DestDir: "{app}\bin\tools\poppler\bin"; Flags: external ignoreversion
Source: "{tmp}\poppler\poppler-25.07.0\share\*"; DestDir: "{app}\bin\tools\poppler\share"; Flags: external recursesubdirs ignoreversion
[Icons]
Name: "{userprograms}\RustyFiles with Fieldglass Beta"; Filename: "{app}\bin\fieldglass.exe"; Parameters: "--launch ""{app}\bin\rustyfiles.exe"""; WorkingDir: "{app}\bin"; IconFilename: "{app}\bin\rustyfiles.exe"
[Run]
Filename: "{app}\bin\fieldglass.exe"; Parameters: "--launch ""{app}\bin\rustyfiles.exe"""; Description: "Open RustyFiles with Fieldglass Beta"; Flags: nowait postinstall skipifsilent
[Code]
function GetFileAttributes(Name: String): Cardinal;
  external 'GetFileAttributesW@kernel32.dll stdcall';

function UnsafePath(Path: String): Boolean;
var Attr: Cardinal;
begin
  Attr := GetFileAttributes(Path);
  Result := (Attr <> $FFFFFFFF) and ((Attr and $400) <> 0);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var Root: String;
begin
  Root := ExpandConstant('{app}');
  Result := '';
  if UnsafePath(Root) or UnsafePath(Root+'\bin') or UnsafePath(Root+'\gemma2') or
     UnsafePath(Root+'\gemma2\runtime') or UnsafePath(Root+'\licenses') or UnsafePath(Root+'\uninstall') then
    Result := 'Cannot install into a linked folder.'
  else if FileExists(Root+'\fieldglass-beta-install.txt') then
    Result := 'Remove the source beta with its uninstall script first.'
  else if DirExists(Root+'\bin') or FileExists(Root+'\stop-workers') or
    FileExists(ExpandConstant('{userprograms}\RustyFiles with Fieldglass Beta.lnk')) then
    Result := 'Remove the previous Fieldglass Beta installation and its shortcut before installing.'
  else if (GetEnv('FIELDGLASS_BETA_PROFILE') <> '') then
    Result := 'Clear the FIELDGLASS_BETA_PROFILE override before installing.';
end;

function BetaInUse(Relative: String): Boolean;
var Path: String; Stream: TFileStream;
begin
  Path := ExpandConstant('{app}\') + Relative;
  Result := False;
  if not FileExists(Path) then exit;
  // Open existing files only. A mapped executable denies write access.
  try
    Stream := TFileStream.Create(Path, fmOpenWrite or fmShareDenyNone);
    Stream.Free;
  except
    Result := True;
  end;
end;

function BetaRunning(): Boolean;
begin
  Result := BetaInUse('bin\fieldglass.exe') or BetaInUse('bin\rustyfiles.exe') or
    BetaInUse('bin\directlook.exe') or BetaInUse('bin\rustyfiles-shellguard.exe') or
    BetaInUse('gemma2\runtime\llama-server.exe');
end;

function InitializeUninstall(): Boolean;
var I: Integer; Stop: String;
begin
  Stop := ExpandConstant('{app}\stop-workers');
  Result := False;
  if FileExists(Stop) or UnsafePath(Stop) then exit;
  if not SaveStringToFile(Stop, 'pause', False) then exit;
  try
    for I := 1 to 20 do begin
      if not BetaRunning() then begin
        Result := True;
        exit;
      end;
      Sleep(500);
    end;
    SuppressibleMsgBox('Choose Quit from the RustyFiles Beta tray icon. Close DirectLook and retry after indexing stops.', mbError, MB_OK, IDOK);
  finally
    DeleteFile(Stop);
  end;
end;
