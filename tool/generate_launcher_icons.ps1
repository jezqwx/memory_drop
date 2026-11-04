Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectRoot 'assets/images/app_icon.png'
$resPath = Join-Path $projectRoot 'android/app/src/main/res'

$size = 1024
$bitmap = [System.Drawing.Bitmap]::new($size, $size)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$roundedSquare = [System.Drawing.Drawing2D.GraphicsPath]::new()
$gradient = $null
$white = $null
$sparkle = $null

try {
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $graphics.Clear([System.Drawing.Color]::Transparent)

    $corner = 256
    $diameter = $corner * 2
    $roundedSquare.AddArc(0, 0, $diameter, $diameter, 180, 90)
    $roundedSquare.AddArc($size - $diameter, 0, $diameter, $diameter, 270, 90)
    $roundedSquare.AddArc($size - $diameter, $size - $diameter, $diameter, $diameter, 0, 90)
    $roundedSquare.AddArc(0, $size - $diameter, $diameter, $diameter, 90, 90)
    $roundedSquare.CloseFigure()

    $gradient = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.PointF]::new(0, 0),
        [System.Drawing.PointF]::new($size, $size),
        [System.Drawing.ColorTranslator]::FromHtml('#5871FF'),
        [System.Drawing.ColorTranslator]::FromHtml('#8752F2')
    )
    $graphics.FillPath($gradient, $roundedSquare)

    $white = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    $diamond = [System.Drawing.PointF[]]@(
        [System.Drawing.PointF]::new(512, 266),
        [System.Drawing.PointF]::new(758, 512),
        [System.Drawing.PointF]::new(512, 758),
        [System.Drawing.PointF]::new(266, 512)
    )
    $graphics.FillPolygon($white, $diamond)

    $sparkle = [System.Drawing.SolidBrush]::new(
        [System.Drawing.ColorTranslator]::FromHtml('#AF87FF')
    )

    function Draw-Sparkle($canvas, $brush, [float]$centerX, [float]$centerY, [float]$outer, [float]$inner) {
        $points = [System.Drawing.PointF[]]::new(8)
        for ($i = 0; $i -lt 8; $i++) {
            $angle = (-90 + $i * 45) * [Math]::PI / 180
            $radius = if ($i % 2 -eq 0) { $outer } else { $inner }
            $points[$i] = [System.Drawing.PointF]::new(
                [float]($centerX + [Math]::Cos($angle) * $radius),
                [float]($centerY + [Math]::Sin($angle) * $radius)
            )
        }
        $canvas.FillPolygon($brush, $points)
    }

    Draw-Sparkle $graphics $sparkle 677 647 72 18
    Draw-Sparkle $graphics $sparkle 743 565 34 9
    Draw-Sparkle $graphics $sparkle 737 730 28 8

    $bitmap.Save($sourcePath, [System.Drawing.Imaging.ImageFormat]::Png)

    $densities = [ordered]@{
        'mdpi' = 48
        'hdpi' = 72
        'xhdpi' = 96
        'xxhdpi' = 144
        'xxxhdpi' = 192
    }
    foreach ($density in $densities.Keys) {
        $pixels = $densities[$density]
        $icon = [System.Drawing.Bitmap]::new($pixels, $pixels)
        $iconGraphics = [System.Drawing.Graphics]::FromImage($icon)
        try {
            $iconGraphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $iconGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $iconGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $iconGraphics.DrawImage($bitmap, 0, 0, $pixels, $pixels)
            $icon.Save(
                (Join-Path $resPath "mipmap-$density/ic_launcher.png"),
                [System.Drawing.Imaging.ImageFormat]::Png
            )
        } finally {
            $iconGraphics.Dispose()
            $icon.Dispose()
        }
    }
} finally {
    if ($sparkle) { $sparkle.Dispose() }
    if ($white) { $white.Dispose() }
    if ($gradient) { $gradient.Dispose() }
    $roundedSquare.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}
