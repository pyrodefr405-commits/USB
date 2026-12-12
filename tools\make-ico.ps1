Add-Type -AssemblyName System.Drawing

$root = Split-Path $PSScriptRoot -Parent
$src  = Join-Path $root 'logo.png'
$dst  = Join-Path $root 'logo.ico'
if (-not (Test-Path -LiteralPath $src)) { throw "logo.png introuvable" }

$sizes = @(16, 32, 48, 64, 128, 256)
$pngs  = @()
$img   = [System.Drawing.Image]::FromFile($src)

foreach ($s in $sizes) {
    $bmp = New-Object System.Drawing.Bitmap($s, $s)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.Clear([System.Drawing.Color]::Black)
    $sc = [Math]::Min($s / $img.Width, $s / $img.Height)
    $w = [int]($img.Width * $sc)
    $h = [int]($img.Height * $sc)
    $g.DrawImage($img, [int](($s - $w) / 2), [int](($s - $h) / 2), $w, $h)
    $g.Dispose()
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $pngs += , $ms.ToArray()
    $ms.Dispose()
    $bmp.Dispose()
}
$img.Dispose()

$fs = [System.IO.File]::Create($dst)
$bw = New-Object System.IO.BinaryWriter($fs)
$bw.Write([uint16]0)
$bw.Write([uint16]1)
$bw.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $b = $sizes[$i]
    $dim = 0
    if ($b -lt 256) { $dim = $b }
    $bw.Write([byte]$dim)
    $bw.Write([byte]$dim)
    $bw.Write([byte]0)
    $bw.Write([byte]0)
    $bw.Write([uint16]1)
    $bw.Write([uint16]32)
    $bw.Write([uint32]$pngs[$i].Length)
    $bw.Write([uint32]$offset)
    $offset += $pngs[$i].Length
}
foreach ($p in $pngs) { $bw.Write($p) }
$bw.Flush()
$bw.Dispose()
$fs.Dispose()
Write-Host "logo.ico ecrit : $dst"
