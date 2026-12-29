param([switch]$Capturas)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$godot = $env:GODOT
if (-not $godot) {
    $godot = Get-ChildItem -Path "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*\Godot_v4*-stable_win64_console.exe" -File |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $godot) { throw 'Defina GODOT com o caminho do executavel.' }
foreach($name in 'revisao-godot','revisao-animacao','parecer','folhas'){
    New-Item -ItemType Directory -Force -Path "$root\build\qa\$name" | Out-Null
}
$ErrorActionPreference = 'Continue'
$qa = "$root\build\qa"
& $godot --headless --path $root --import > "$qa\parecer\import.log" 2>&1
if ($LASTEXITCODE -ne 0 -or (Select-String -Path "$qa\parecer\import.log" -Pattern 'ERROR:')) { throw 'Falha ao importar' }
foreach($fps in 30,60,120) {
    foreach($test in 'review','coverage','travel','ink') {
        $log="$qa\revisao-godot\$($test)_$fps.log"
        & $godot --path $root --headless --fixed-fps $fps --quit-after 6000 --script "res://tests/revisao/$test.gd" -- --ensaio --demo > $log 2>&1
        $status=$LASTEXITCODE
        $last=Select-String -Path $log -Pattern 'Verificacoes \d+ falhas 0'
        if ($status -ne 0 -or -not $last -or (Select-String -Path $log -Pattern 'ERROR:|^FALHA ')) { throw "Falha em $log" }
        Write-Output "$fps FPS $test $($last.Line)"
    }
}
if ($Capturas) {
    foreach($test in 'player_sheets','ink_burst','revisao/montar') {
        $log="$qa\parecer\$(Split-Path -Leaf $test).log"
        & $godot --path $root --position -3000,-3000 --disable-vsync --fixed-fps 60 --quit-after 6000 --script "res://tests/$test.gd" -- --ensaio --demo --foto > $log 2>&1
        $status=$LASTEXITCODE
        if ($status -ne 0 -or (Select-String -Path $log -Pattern 'ERROR:|^FALHA ') -or -not (Select-String -Path $log -Pattern 'Fim .*falhas=0|exposicoes=750 ausentes=\[\]')) { throw "Falha em $log" }
        Get-Content -LiteralPath $log -Tail 1
    }
}
