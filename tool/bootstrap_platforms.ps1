$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw "Flutter não encontrado no PATH." }
$Temp = Join-Path $env:TEMP ("masterclass_backup_" + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $Temp | Out-Null
Copy-Item pubspec.yaml $Temp
Copy-Item analysis_options.yaml $Temp
Copy-Item lib $Temp -Recurse
Copy-Item assets $Temp -Recurse
if (Test-Path test) { Copy-Item test $Temp -Recurse }
flutter create --project-name techlab_academy --org com.victorams12 --platforms=android,ios,web,windows,linux,macos .
Remove-Item lib, assets -Recurse -Force
if (Test-Path test) { Remove-Item test -Recurse -Force }
Copy-Item (Join-Path $Temp "pubspec.yaml") .
Copy-Item (Join-Path $Temp "analysis_options.yaml") .
Copy-Item (Join-Path $Temp "lib") . -Recurse
Copy-Item (Join-Path $Temp "assets") . -Recurse
if (Test-Path (Join-Path $Temp "test")) { Copy-Item (Join-Path $Temp "test") . -Recurse }
Remove-Item $Temp -Recurse -Force
flutter pub get
Write-Host "Plataformas geradas e dependências resolvidas."
