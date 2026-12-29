param([ValidateSet('jogar', 'editor', 'testar', 'treino', 'skate', 'fase', 'testar-fase', 'bancada')][string]$Acao = 'jogar', [switch]$Foto)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$godot = $env:GODOT
if (-not $godot) {
    $godot = (Get-Command -Name 'godot.exe' -ErrorAction SilentlyContinue).Source
}
if (-not $godot) {
    $packages = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'
    $godot = Get-ChildItem -Path "$packages\GodotEngine.GodotEngine_*\Godot_v4*-stable_win64_console.exe" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $godot -or -not (Test-Path -LiteralPath $godot -PathType Leaf)) {
    throw 'Godot 4 nao encontrada. Defina GODOT com o caminho do executavel.'
}
$console = $godot -replace '(?<!_console)\.exe$', '_console.exe'
if (Test-Path -LiteralPath $console -PathType Leaf) { $godot = $console }

$testing = $Acao -in ('testar', 'testar-fase')
if ($testing -or ($Acao -ne 'editor' -and -not (Test-Path -LiteralPath (Join-Path $root '.godot\imported')))) {
    & $godot --headless --path $root --import
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
if ($testing) {
    $suites = @('rasura_combo', 'single_screen', 'quay_audio', 'arena_fx', 'transition_router', 'skate_biome', 'locomotion_fluidity', 'biome_gate', 'input_router', 'gm_feel', 'kick', 'phase_route')
    if ($Acao -eq 'testar') {
        $suites = @('playground', 'combat_lab', 'combat_skate', 'red_jacket', 'player_sheets', 'idle_tricks', 'ink_burst', 'skatista', 'stage_01', 'dynamic_camera', 'ink_stage') + $suites
    }
    $qa = Join-Path $root 'build\qa'
    New-Item -ItemType Directory -Force -Path $qa | Out-Null
    $display = @('--headless')
    $gameArgs = @('--', '--ensaio', '--demo')
    if ($Foto) {
        $display = @('--position', '-3000,-3000', '--disable-vsync')
        $gameArgs += '--foto'
    }
    foreach ($suite in $suites) {
        $log = Join-Path $qa "$suite.log"
        $ErrorActionPreference = 'Continue'
        & $godot @display --path $root --fixed-fps 60 --quit-after 6600 --script "res://tests/$suite.gd" @gameArgs > $log 2>&1
        $status = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        $output = Get-Content -LiteralPath $log
        $output
        if ($status -ne 0 -or $output -match 'ERROR:|^FALHA ' -or -not ($output -match '^Fim .*falhas=0$')) { exit 1 }
    }
    exit 0
}
$exe = $godot -replace '_console\.exe$', '.exe'
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { $exe = $godot }
$start = @{ FilePath = $exe; WorkingDirectory = $root; WindowStyle = 'Normal' }
if ($Acao -eq 'editor') { $start.ArgumentList = @('--editor') }
if ($Acao -eq 'treino') { $start.ArgumentList = @('res://scenes/levels/combat_lab.tscn') }
if ($Acao -eq 'skate') { $start.ArgumentList = @('res://scenes/combat_skate.tscn') }
if ($Acao -eq 'fase') { $start.ArgumentList = @('--','--ensaio','--demo') }
if ($Acao -eq 'bancada') { $start.ArgumentList = @('res://scenes/sandbox/playground_combate.tscn','--','--ensaio','--demo') }
Start-Process @start
