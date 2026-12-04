# Crea el paquete .msix de Sailock para Microsoft Store.
# Uso (desde la carpeta del proyecto, C:\Users\albaa\Sailock.Windows):
#   .\msix\build-msix.ps1 -IdentityName "..." -Publisher "CN=..." -PublisherDisplayName "..."
# Los tres valores salen de Partner Center > Administración de productos > Identidad del producto.
param(
    [Parameter(Mandatory = $true)][string]$IdentityName,
    [Parameter(Mandatory = $true)][string]$Publisher,
    [Parameter(Mandatory = $true)][string]$PublisherDisplayName,
    [string]$Version = "2.3.2.0"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $root "src-tauri\target\release\sailock-desktop.exe"
$icons = Join-Path $root "src-tauri\icons"
$work = Join-Path $root "msix\layout"
$out = Join-Path $root "msix\Sailock_$Version`_x64.msix"

if (-not (Test-Path $exe)) { throw "No encuentro $exe. Ejecuta antes: npm run tauri build" }

# Busca makeappx.exe en el Windows SDK
$makeappx = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin" -Recurse -Filter makeappx.exe -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match "\\x64\\" } | Sort-Object FullName -Descending | Select-Object -First 1
if (-not $makeappx) { throw "No encuentro makeappx.exe. Instala el Windows SDK (ver instrucciones)." }

if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Path (Join-Path $work "Assets") | Out-Null

Copy-Item $exe $work
foreach ($f in "StoreLogo.png", "Square44x44Logo.png", "Square150x150Logo.png") {
    Copy-Item (Join-Path $icons $f) (Join-Path $work "Assets\$f")
}

$manifest = Get-Content (Join-Path $PSScriptRoot "AppxManifest.template.xml") -Raw
$manifest = $manifest.Replace("__IDENTITY_NAME__", $IdentityName).Replace("__PUBLISHER__", $Publisher).Replace("__PUBLISHER_DISPLAY_NAME__", $PublisherDisplayName).Replace("__VERSION__", $Version)
[System.IO.File]::WriteAllText((Join-Path $work "AppxManifest.xml"), $manifest, (New-Object System.Text.UTF8Encoding($false)))

if (Test-Path $out) { Remove-Item $out -Force }
& $makeappx.FullName pack /d $work /p $out /o
if ($LASTEXITCODE -ne 0) { throw "makeappx ha fallado" }

Write-Host ""
Write-Host "Listo: $out"
