#requires -Version 7.2
# Stages what the setup program carries: Fieldglass and the patched RustyFiles host (MIT),
# the Visual C++ runtime for the downloaded tools, and license notices. Third-party tools and
# model weights are not staged: setup downloads them from their publishers (Fieldglass.iss).
param(
 [Parameter(Mandatory)][string]$Stage,
 [Parameter(Mandatory)][string]$HostCheckout,
 [Parameter(Mandatory)][string]$HostBuild,
 [Parameter(Mandatory)][string]$Provider,
 [Parameter(Mandatory)][string]$Crt
)
$ErrorActionPreference='Stop'
$Stage=[IO.Path]::GetFullPath($Stage)
if(Test-Path -LiteralPath $Stage){throw 'Supply a new staging directory.'}
foreach($sub in 'bin','crt','licenses'){New-Item -ItemType Directory -Path (Join-Path $Stage $sub) | Out-Null}
foreach($file in 'rustyfiles.exe','directlook.exe','rustyfiles-shellguard.exe'){
 Copy-Item -LiteralPath (Join-Path $HostBuild $file) -Destination "$Stage/bin"
}
Copy-Item -LiteralPath $Provider -Destination "$Stage/bin/fieldglass.exe"
foreach($file in Get-ChildItem -LiteralPath "$Stage/bin" -File){
 $bytes=[IO.File]::ReadAllBytes($file.FullName)
 foreach($encoding in [Text.Encoding]::ASCII,[Text.Encoding]::Unicode){
  if($encoding.GetString($bytes).IndexOf($env:USERNAME,[StringComparison]::OrdinalIgnoreCase) -ge 0){throw "Review local build path in $($file.Name)"}
 }
}
# llama.cpp and Poppler need the runtime; Fieldglass and RustyFiles link it statically.
$runtime=@(Get-ChildItem -LiteralPath $Crt -File -Filter '*.dll')
if(!($runtime.Name -contains 'vcruntime140.dll' -and $runtime.Name -contains 'msvcp140.dll')){throw 'Supply the x64 Microsoft.VC14x.CRT redistributable directory.'}
$runtime | Copy-Item -Destination "$Stage/crt"

$licenses="$Stage/licenses"
Copy-Item -LiteralPath "$PSScriptRoot/../LICENSE" -Destination "$licenses/Fieldglass.txt"
Copy-Item -LiteralPath "$PSScriptRoot/../rustyfiles/RustyFiles-LICENSE" -Destination "$licenses/RustyFiles.txt"
Copy-Item -LiteralPath "$PSScriptRoot/NOTICE.txt" -Destination $licenses
$notices=@(
 @('llama.cpp.txt','https://raw.githubusercontent.com/ggml-org/llama.cpp/b13435/LICENSE','94F29BBED6A22C35B992C5C6EBF0E7C92F13B836B90F36F461C9CF2F0F1D010D'),
 @('Apache-2.0.txt','https://www.apache.org/licenses/LICENSE-2.0.txt','CFC7749B96F63BD31C3C42B5C471BF756814053E847C10F3EB003417BC523D30'),
 @('MPL-2.0.txt','https://www.mozilla.org/media/MPL/2.0/index.txt','3F3D9E0024B1921B067D6F7F88DEB4A60CBE7A78E76C64E3F1D7FC3B779B9D04')
)
foreach($item in $notices){
 $dest=Join-Path $licenses $item[0]
 curl.exe --max-time 45 --fail --silent --show-error --location $item[1] -o $dest
 if($LASTEXITCODE -or (Get-FileHash -LiteralPath $dest).Hash -ne $item[2]){throw "Check third-party notice $dest"}
}
$third="$licenses/THIRD-PARTY-NOTICES.txt"
Set-Content -LiteralPath $third -Encoding utf8NoBOM -Value "Rust crates compiled into rustyfiles.exe, directlook.exe, rustyfiles-shellguard.exe and fieldglass.exe.`n"
& "$PSScriptRoot/notices.ps1" -Manifest (Join-Path $HostCheckout 'Cargo.toml') -Packages rf-app,rf-shellguard -Output $third -Title 'RustyFiles host'
& "$PSScriptRoot/notices.ps1" -Manifest "$PSScriptRoot/../backend/Cargo.toml" -Packages fieldglass -Output $third -Title 'Fieldglass provider'
$mit=@'
==== Standard license texts for crates that ship no license file ====

---- MIT
Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
associated documentation files (the "Software"), to deal in the Software without restriction,
including without limitation the rights to use, copy, modify, merge, publish, distribute,
sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or
substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES
OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

---- Apache-2.0: see Apache-2.0.txt
---- MPL-2.0: see MPL-2.0.txt. Source for each MPL-2.0 crate is at the crates.io address listed above.
'@
Add-Content -LiteralPath $third -Value $mit -Encoding utf8NoBOM
$files=Get-ChildItem -LiteralPath $Stage -Recurse -Force
if($files | Where-Object {($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $_.Name -match '\.(pdb|log|sqlite.*|env|key|pfx|lnk|py)$'}){throw 'Unexpected data in staging directory'}
Write-Host "Staged $Stage"
