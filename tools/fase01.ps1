param([switch]$Testar, [switch]$Foto)
# A fase usa a entrada do projeto principal com o perfil isolado de ensaio.
$acao = if ($Testar) { 'testar-fase' } else { 'fase' }
& (Join-Path $PSScriptRoot 'godot.ps1') -Acao $acao -Foto:$Foto
exit $LASTEXITCODE
