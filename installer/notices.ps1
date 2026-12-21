#requires -Version 7.2
# Writes the license notices of every Rust crate compiled into the shipped executables.
# The setup program carries these binaries, so their MIT/Apache/MPL notices travel with them.
param(
 [Parameter(Mandatory)][string]$Manifest,
 [Parameter(Mandatory)][string[]]$Packages,
 [Parameter(Mandatory)][string]$Output,
 [Parameter(Mandatory)][string]$Title
)
$ErrorActionPreference='Stop'
$Packages=$Packages -split ',' | ForEach-Object Trim  # pwsh -File passes a,b as one string
$json=& cargo +1.100.1 metadata --format-version 1 --locked --filter-platform x86_64-pc-windows-msvc --manifest-path $Manifest
if($LASTEXITCODE){throw "cargo metadata failed for $Manifest"}
$meta=$json | ConvertFrom-Json -Depth 64
$byId=@{}; foreach($p in $meta.packages){$byId[$p.id]=$p}
$nodes=@{}; foreach($n in $meta.resolve.nodes){$nodes[$n.id]=$n}
$roots=$meta.packages | Where-Object { $Packages -contains $_.name }
if(@($roots).Count -ne $Packages.Count){throw "Missing root package in $Manifest"}
# Normal and build dependencies; dev-only crates never reach the executables.
$seen=[Collections.Generic.HashSet[string]]::new()
$stack=[Collections.Generic.Stack[string]]::new()
foreach($r in $roots){$stack.Push($r.id)}
while($stack.Count){
 $id=$stack.Pop()
 if(!$seen.Add($id)){continue}
 foreach($d in $nodes[$id].deps){
  if($d.dep_kinds | Where-Object { $null -eq $_.kind -or $_.kind -eq 'build' }){$stack.Push($d.pkg)}
 }
}
$pattern='^(LICEN[CS]E|COPYING|NOTICE|COPYRIGHT|UNLICENSE)([-_.].*)?$'
$out=[Text.StringBuilder]::new()
[void]$out.AppendLine("==== $Title ====").AppendLine()
foreach($p in ($seen | ForEach-Object { $byId[$_] } | Sort-Object name,version)){
 if(!$p.source){continue}  # Workspace members are covered by their project's own license file.
 $source=if($p.source -like 'registry+*'){"https://crates.io/crates/$($p.name)/$($p.version)"}else{($p.source -split '#')[0] -replace '^git\+',''}
 $license=if($p.license){$p.license}else{'see license file'}
 [void]$out.AppendLine("---- $($p.name) $($p.version)").AppendLine("License: $license").AppendLine("Source: $source")
 $dir=Split-Path -Parent $p.manifest_path
 $files=@(Get-ChildItem -LiteralPath $dir -File | Where-Object Name -match $pattern | Sort-Object Name)
 # Crates inside a git repository often keep the license at the repository root,
 # a few levels above the crate (cargo's checkout is <name>-<hash>/<rev>/...).
 $up=$dir
 for($i=0; !$files.Count -and $p.source -notlike 'registry+*' -and $i -lt 4; $i++){
  $up=Split-Path -Parent $up
  if(!$up -or (Split-Path -Leaf $up) -eq 'checkouts'){break}
  $files=@(Get-ChildItem -LiteralPath $up -File | Where-Object Name -match $pattern | Sort-Object Name)
 }
 foreach($f in $files){
  [void]$out.AppendLine().AppendLine("[$($f.Name)]").AppendLine((Get-Content -LiteralPath $f.FullName -Raw).TrimEnd())
 }
 if(!$files.Count){[void]$out.AppendLine("The crate ships no license file; the standard text for its license is at the end of this file.")}
 [void]$out.AppendLine()
}
$text=$out.ToString()
foreach($local in $env:USERPROFILE,$env:USERNAME){
 if($local -and $text.IndexOf($local,[StringComparison]::OrdinalIgnoreCase) -ge 0){throw "Notices contain a local path or user name"}
}
Add-Content -LiteralPath $Output -Value $text -Encoding utf8NoBOM
Write-Host "${Title}: $(@($seen).Count) crates"
