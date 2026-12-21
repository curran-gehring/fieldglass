#requires -Version 7.2
# Compiles the setup program from a stage made by stage.ps1. With -Sign, the four executables,
# the setup program and its uninstaller are signed by that script (called as: python <Sign> <file>).
param(
 [Parameter(Mandatory)][string]$Stage,
 [Parameter(Mandatory)][string]$Output,
 [string]$Sign,
 [string]$Compiler = "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
)
$ErrorActionPreference='Stop'
$Stage=(Resolve-Path -LiteralPath $Stage).Path
$Output=[IO.Path]::GetFullPath($Output)
$null=New-Item -ItemType Directory -Path $Output -Force
foreach($file in 'bin/fieldglass.exe','bin/rustyfiles.exe','bin/directlook.exe','bin/rustyfiles-shellguard.exe','crt/vcruntime140.dll','licenses/THIRD-PARTY-NOTICES.txt'){
 if(!(Test-Path -LiteralPath (Join-Path $Stage $file) -PathType Leaf)){throw "Missing staged file $file"}
}
$version=(Select-String -LiteralPath "$PSScriptRoot/Fieldglass.iss" -Pattern '^AppVersion=(.+)$').Matches[0].Groups[1].Value
$name="Fieldglass-$version-windows-x64-setup.exe"
$arguments=@('/Q',"/DStage=$Stage","/O$Output")
if($Sign){
 $Sign=(Resolve-Path -LiteralPath $Sign).Path
 foreach($exe in Get-ChildItem -LiteralPath "$Stage/bin" -Filter '*.exe'){
  & python $Sign $exe.FullName
  if($LASTEXITCODE){throw "Signing $($exe.Name) failed"}
 }
 # $q is Inno Setup's quote; literal quotes would be escaped by PowerShell 7's argument passing.
 $arguments+=@('/DSign',"/Sfgsign=python `$q$Sign`$q `$f")
}
& $Compiler @arguments "$PSScriptRoot/Fieldglass.iss"
if($LASTEXITCODE){throw 'Installer compilation failed'}
$hash=(Get-FileHash -LiteralPath "$Output/$name").Hash.ToLowerInvariant()
"$hash  $name" | Set-Content -LiteralPath "$Output/$name.sha256" -Encoding ascii
Get-Item -LiteralPath "$Output/$name" | Select-Object Name,Length
Write-Output $hash
