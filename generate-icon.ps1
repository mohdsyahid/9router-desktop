# Generate 9router.ico (64x64 drawn, saved as icon) - red rounded tile + "9R" label.
Add-Type -AssemblyName System.Drawing

$path = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "9router.ico"

$bmp = New-Object System.Drawing.Bitmap 64, 64
$g   = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode     = "AntiAlias"
$g.TextRenderingHint = "AntiAliasGridFit"
$g.Clear([System.Drawing.Color]::Transparent)

# rounded tile (red)
$bg = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 224, 58, 31))
$path2 = New-Object System.Drawing.Drawing2D.GraphicsPath
$r = 12
$path2.AddArc(2, 2, $r, $r, 180, 90)
$path2.AddArc(64 - $r - 2, 2, $r, $r, 270, 90)
$path2.AddArc(64 - $r - 2, 64 - $r - 2, $r, $r, 0, 90)
$path2.AddArc(2, 64 - $r - 2, $r, $r, 90, 90)
$path2.CloseFigure()
$g.FillPath($bg, $path2)

# "9R" label (white)
$font = New-Object System.Drawing.Font ("Arial", 26, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$brush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)
$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center
$rect = New-Object System.Drawing.RectangleF (2, 2, 60, 60)
$g.DrawString("9R", $font, $brush, $rect, $sf)

$hIcon = $bmp.GetHicon()
$icon  = [System.Drawing.Icon]::FromHandle($hIcon)
$fs    = [System.IO.File]::Create($path)
$icon.Save($fs)
$fs.Close()

$g.Dispose(); $bmp.Dispose()
Write-Host "OK - $path"