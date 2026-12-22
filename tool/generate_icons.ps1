# Generates MGARH launcher / PWA icons from the same visual language as the
# in-app MgLogo widget (blue gradient tile, white M monogram, orange door).
# Usage: powershell -ExecutionPolicy Bypass -File tool/generate_icons.ps1
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

function New-RoundedPath {
    param([float]$x, [float]$y, [float]$w, [float]$h, [float]$r)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function New-Mark {
    param([string]$path, [int]$size, [bool]$maskable)
    $bitmap = New-Object System.Drawing.Bitmap($size, $size)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $graphics.Clear([System.Drawing.Color]::Transparent)

    # Full-bleed blue background. Maskable icons keep the mark inside the
    # 80% safe zone; legacy icons use a rounded tile.
    $blueDark = [System.Drawing.Color]::FromArgb(255, 30, 58, 138)
    $blue = [System.Drawing.Color]::FromArgb(255, 29, 78, 216)
    $rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        $rect, $blueDark, $blue, 45.0)
    if ($maskable) {
        $graphics.FillRectangle($brush, $rect)
    } else {
        $tileRadius = [float]($size * 0.22)
        $tile = New-RoundedPath 0 0 $size $size $tileRadius
        $graphics.FillPath($brush, $tile)
        $tile.Dispose()
    }
    $brush.Dispose()

    $inner = if ($maskable) { $size * 0.58 } else { $size * 0.78 }
    $offset = ($size - $inner) / 2.0

    # Orange door accent, bottom-right, same proportions as MgLogo.
    $doorWidth = $inner * 0.18
    $doorHeight = $inner * 0.42
    $doorX = $offset + $inner - $inner * 0.14 - $doorWidth
    $doorY = $offset + $inner - $doorHeight
    $doorRadius = [float]($inner * 0.08)
    $doorPath = New-RoundedPath $doorX $doorY $doorWidth $doorHeight $doorRadius
    $orange = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 249, 115, 22))
    $graphics.FillPath($orange, $doorPath)
    $orange.Dispose()
    $doorPath.Dispose()

    # White M monogram.
    $fontSize = [float]($inner * 0.62)
    $font = New-Object System.Drawing.Font(
        "Segoe UI", $fontSize, [System.Drawing.FontStyle]::Bold,
        [System.Drawing.GraphicsUnit]::Pixel)
    $white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $format = New-Object System.Drawing.StringFormat
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $textY = [float]($offset - ($inner * 0.04))
    $textRect = New-Object System.Drawing.RectangleF -ArgumentList @(
        [float]$offset, $textY, [float]$inner, [float]$inner)
    $graphics.DrawString("M", $font, $white, $textRect, $format)
    $white.Dispose()
    $format.Dispose()
    $font.Dispose()
    $graphics.Dispose()

    $directory = Split-Path -Parent $path
    if (-not (Test-Path $directory)) { New-Item -ItemType Directory -Path $directory | Out-Null }
    $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bitmap.Dispose()
    Write-Output "wrote $path ($size x $size, maskable=$maskable)"
}

# Web / PWA
New-Mark (Join-Path $root 'web/favicon.png') 32 $false
New-Mark (Join-Path $root 'web/icons/Icon-192.png') 192 $false
New-Mark (Join-Path $root 'web/icons/Icon-512.png') 512 $false
New-Mark (Join-Path $root 'web/icons/Icon-maskable-192.png') 192 $true
New-Mark (Join-Path $root 'web/icons/Icon-maskable-512.png') 512 $true

# Android legacy launcher icons
$androidSizes = @{
    'mipmap-mdpi' = 48
    'mipmap-hdpi' = 72
    'mipmap-xhdpi' = 96
    'mipmap-xxhdpi' = 144
    'mipmap-xxxhdpi' = 192
}
foreach ($entry in $androidSizes.GetEnumerator()) {
    New-Mark (Join-Path $root "android/app/src/main/res/$($entry.Key)/ic_launcher.png") $entry.Value $false
}
