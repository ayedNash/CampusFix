# Run from any directory with Windows PowerShell (WPF is included with Windows).
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore,WindowsBase
$resources = Join-Path $PSScriptRoot '../../android/app/src/main/res'
$utf8 = [Text.UTF8Encoding]::new($false)

function Read-Artwork($name) {
    [xml]$svg = Get-Content -LiteralPath (Join-Path $PSScriptRoot "$name.svg") -Raw
    $svg.DocumentElement
}

# The masters use solid SVG paths and optional affine groups.
function Get-Transform($element) {
    $numbers = $element.GetAttribute('transform') -replace '^matrix\(|\)$', ''
    [Windows.Media.Matrix]::Parse(($numbers -replace ' ', ','))
}

function Write-Png($element, [int]$size, $destination) {
    $visual = [Windows.Media.DrawingVisual]::new()
    $drawing = $visual.RenderOpen()
    $scale = $size / 108.0
    $drawing.PushTransform([Windows.Media.ScaleTransform]::new($scale, $scale))
    $shapes = $element
    if ($element.FirstChild.LocalName -eq 'g') {
        $shapes = $element.FirstChild
        $drawing.PushTransform([Windows.Media.MatrixTransform]::new((Get-Transform $shapes)))
    }
    foreach ($path in $shapes.ChildNodes) {
        $brush = [Windows.Media.SolidColorBrush]::new([Windows.Media.ColorConverter]::ConvertFromString($path.GetAttribute('fill')))
        $drawing.DrawGeometry($brush, $null, [Windows.Media.Geometry]::Parse($path.GetAttribute('d')))
    }
    $drawing.Close()
    $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new($size, $size, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($visual)
    $encoder = [Windows.Media.Imaging.PngBitmapEncoder]::new()
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [IO.File]::Create($destination)
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
}

function Write-AndroidVector($element, [int]$size, $destination) {
    $lines = @(
        '<!-- Generated from assets/branding. Run export_branding.ps1 to update. -->'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"'
        "    android:width=`"${size}dp`" android:height=`"${size}dp`""
        '    android:viewportWidth="108" android:viewportHeight="108">'
    )
    $shapes = $element
    $indent = '    '
    if ($element.FirstChild.LocalName -eq 'g') {
        $shapes = $element.FirstChild
        $matrix = Get-Transform $shapes
        $lines += "    <group android:scaleX=`"$($matrix.M11)`" android:scaleY=`"$($matrix.M22)`""
        $lines += "        android:translateX=`"$($matrix.OffsetX)`" android:translateY=`"$($matrix.OffsetY)`">"
        $indent = '        '
    }
    foreach ($path in $shapes.ChildNodes) {
        $lines += "$indent<path android:fillColor=`"$($path.GetAttribute('fill'))`""
        $lines += "$indent    android:pathData=`"$($path.GetAttribute('d'))`" />"
    }
    if ($shapes.LocalName -eq 'g') { $lines += '    </group>' }
    $lines += '</vector>'
    [IO.File]::WriteAllLines($destination, [string[]]$lines, $utf8)
}

foreach ($name in @('campusfix_logo', 'campusfix_icon_foreground')) {
    Write-Png (Read-Artwork $name) 512 (Join-Path $PSScriptRoot "$name.png")
}

$legacy = Read-Artwork 'campusfix_icon_legacy'
foreach ($density in @{ mdpi = 48; hdpi = 72; xhdpi = 96; xxhdpi = 144; xxxhdpi = 192 }.GetEnumerator()) {
    Write-Png $legacy $density.Value (Join-Path $resources "mipmap-$($density.Key)/ic_launcher.png")
}

$drawable = Join-Path $resources 'drawable'
foreach ($variant in @('campusfix_icon_background', 'campusfix_icon_foreground', 'campusfix_icon_monochrome')) {
    Write-AndroidVector (Read-Artwork $variant) 108 (Join-Path $drawable "$variant.xml")
}
$splash = Read-Artwork 'campusfix_splash'
Write-AndroidVector $splash 108 (Join-Path $drawable 'campusfix_splash_legacy.xml')
Write-AndroidVector $splash 288 (Join-Path $drawable 'campusfix_splash.xml')
