# Convert the approved source PNG to a Roblox RGBA texture.
# Requires Windows PowerShell or PowerShell on Windows, and Node 24+.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$cache = Join-Path $root '.tools'
New-Item -ItemType Directory -Path $cache -Force | Out-Null
Add-Type -AssemblyName System.Drawing
function Export-LumenTexture([string]$Name, [int]$Width, [int]$Height) {
$raw = Join-Path $cache "$Name.bgra"
$source = [System.Drawing.Image]::FromFile((Join-Path $root "assets/Lumen-$Name.png"))
$texture = [System.Drawing.Bitmap]::new($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($texture)
try {
    $graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.DrawImage($source, 0, 0, $Width, $Height)
    $rect = [System.Drawing.Rectangle]::new(0, 0, $Width, $Height)
    $pixels = $texture.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        $buf = [byte[]]::new($Width * $Height * 4)
        [Runtime.InteropServices.Marshal]::Copy($pixels.Scan0, $buf, 0, $buf.Length)
        [System.IO.File]::WriteAllBytes($raw, $buf)
    } finally {
        $texture.UnlockBits($pixels)
    }
} finally {
    $graphics.Dispose()
    $texture.Dispose()
    $source.Dispose()
}
node (Join-Path $PSScriptRoot 'pack-texture.mjs') $raw $Width (Join-Path $root "assets/$Name.model.json")
if ($LASTEXITCODE -ne 0) { throw 'Could not encode the lobby texture.' }
}

Export-LumenTexture 'Orrery' 768 768
Export-LumenTexture 'Aurora' 1024 576
