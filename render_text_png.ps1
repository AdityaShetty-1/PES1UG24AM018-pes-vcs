param(
    [Parameter(Mandatory=$true)][string]$InputPath,
    [Parameter(Mandatory=$true)][string]$OutputPath,
    [string]$Title = ""
)

Add-Type -AssemblyName System.Drawing

$text = Get-Content -Raw -LiteralPath $InputPath
if ($Title) {
    $text = $Title + "`r`n`r`n" + $text
}

$lines = $text -split "`r?`n"
$font = New-Object System.Drawing.Font("Consolas", 14)
$padding = 24

$bitmap = New-Object System.Drawing.Bitmap 1, 1
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)

$maxWidth = 0
foreach ($line in $lines) {
    $size = $graphics.MeasureString($line, $font)
    if ($size.Width -gt $maxWidth) {
        $maxWidth = [int][Math]::Ceiling($size.Width)
    }
}

$lineHeight = [int][Math]::Ceiling($graphics.MeasureString("Ag", $font).Height)
$graphics.Dispose()
$bitmap.Dispose()

$width = [Math]::Max(900, $maxWidth + ($padding * 2))
$height = [Math]::Max(300, ($lineHeight * [Math]::Max(1, $lines.Count)) + ($padding * 2))

$image = New-Object System.Drawing.Bitmap $width, $height
$g = [System.Drawing.Graphics]::FromImage($image)
$g.Clear([System.Drawing.Color]::FromArgb(20, 22, 27))
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 238, 247))
$y = $padding
foreach ($line in $lines) {
    $g.DrawString($line, $font, $brush, $padding, $y)
    $y += $lineHeight
}

$dir = Split-Path -Parent $OutputPath
if ($dir) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

$image.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$image.Dispose()
$brush.Dispose()
$font.Dispose()
