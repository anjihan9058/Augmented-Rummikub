# Run from a checkout that has Rojo in PATH, or from the prepared local folder.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$rojo = Join-Path $root '.tools/rojo/rojo.exe'
if (-not (Test-Path -LiteralPath $rojo -PathType Leaf)) {
    $rojo = (Get-Command rojo -CommandType Application -ErrorAction Stop).Source
}
& $rojo build (Join-Path $root 'default.project.json') -o (Join-Path $root 'Lumen.rbxl')
if ($LASTEXITCODE -ne 0) { throw 'Rojo could not package Lumen.rbxl.' }
& $rojo build (Join-Path $root 'default.project.json') -o (Join-Path $root 'Lumen.rbxlx')
if ($LASTEXITCODE -ne 0) { throw 'Rojo could not package Lumen.rbxlx.' }
