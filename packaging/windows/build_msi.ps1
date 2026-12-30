# Builds dist\FireRaccoon-windows-x64.msi from the finished Windows release
# build. Used by CI on every pull request and by the release workflow, so an
# installer that no longer builds is found before a release needs it.
$ErrorActionPreference = 'Stop'

$wix = "${env:ProgramFiles(x86)}\WiX Toolset v3.14\bin"
if (-not (Test-Path $wix)) { $wix = (Get-ChildItem "${env:ProgramFiles(x86)}\WiX Toolset*\bin")[0].FullName }
$env:Path = "$wix;$env:Path"
New-Item -ItemType Directory -Force -Path dist | Out-Null
$release = 'build\windows\x64\runner\Release'
$files = 'build\msi-files'
$out = 'build\msi'
# product.wxs names the exe itself, for its shortcut. The DLLs and the data
# folder it cannot start without are listed by heat.
Copy-Item $release $files -Recurse
Remove-Item "$files\fireraccoon.exe"
New-Item -ItemType Directory -Force -Path $out | Out-Null
# Without a new version Windows leaves the installed one in place.
$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([0-9.]+)').Matches[0].Groups[1].Value
heat.exe dir $files -cg AppFiles -dr INSTALLFOLDER -ag -srd -sreg -sfrag -scom `
  -var var.FilesDir -out "$out\files.wxs"
if ($LASTEXITCODE) { exit $LASTEXITCODE }
candle.exe -arch x64 packaging\windows\product.wxs "$out\files.wxs" -out "$out\" `
  "-dSourceDir=$release" "-dFilesDir=$files" "-dVersion=$version"
if ($LASTEXITCODE) { exit $LASTEXITCODE }
light.exe "$out\product.wixobj" "$out\files.wixobj" -out dist\FireRaccoon-windows-x64.msi
if ($LASTEXITCODE) { exit $LASTEXITCODE }
