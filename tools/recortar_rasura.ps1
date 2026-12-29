$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$godot = $env:GODOT
if (-not $godot) {
    $godot = (Get-Command godot.exe -ErrorAction SilentlyContinue).Source
}
if (-not $godot) {
    $godot = Get-ChildItem -Path "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*\Godot_v4*-stable_win64_console.exe" -File |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $godot) { throw 'Defina GODOT com o executavel Godot 4.' }
Push-Location $root
try {
    & node tools/rasura.mjs
    if ($LASTEXITCODE) { throw 'Falha ao desenhar os atlas.' }
    if (-not (Test-Path '.godot/imported')) {
        & $godot --headless --path . --import
        if ($LASTEXITCODE) { throw 'Falha ao importar fontes.' }
    }
    & $godot --headless --path . --script res://tools/slice_rasura_sheets.gd
    if ($LASTEXITCODE) { throw 'Falha ao recortar.' }
    & $godot --headless --path . --import
    if ($LASTEXITCODE) { throw 'Falha ao importar PNGs.' }
    & $godot --headless --path . --script res://tools/slice_rasura_sheets.gd -- --pack
    if ($LASTEXITCODE) { throw 'Falha ao gravar SpriteFrames.' }
} finally {
    Pop-Location
}
