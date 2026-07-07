# PowerShell script to generate placeholder PNG images for Cura Cart
Add-Type -AssemblyName System.Drawing

function New-TextBitmap {
  param($path, $w, $h, $bg, $fg, $text, $fontSize)
  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'HighQuality'
  $brush = New-Object System.Drawing.SolidBrush(([System.Drawing.Color]::FromArgb(0xFF, [System.Drawing.Color]::FromName($bg).R, [System.Drawing.Color]::FromName($bg).G, [System.Drawing.Color]::FromName($bg).B)))
  $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0xFF, [int]("0x" + $bg.Substring(1,2)), [int]("0x" + $bg.Substring(3,2)), [int]("0x" + $bg.Substring(5,2))))
  $g.FillRectangle($brush, 0, 0, $w, $h)
  $f = New-Object System.Drawing.Font("Segoe UI", $fontSize, [System.Drawing.FontStyle]::Bold)
  $b2 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0xFF, [int]("0x" + $fg.Substring(1,2)), [int]("0x" + $fg.Substring(3,2)), [int]("0x" + $fg.Substring(5,2))))
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = 'Center'
  $sf.LineAlignment = 'Center'
  $g.DrawString($text, $f, $b2, [System.Drawing.RectangleF]::new(0, 0, $w, $h), $sf)
  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Host "  Created: $path"
}

function New-ColoredBitmap {
  param($path, $w, $h, $bg)
  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'HighQuality'
  $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0xFF, [int]("0x" + $bg.Substring(1,2)), [int]("0x" + $bg.Substring(3,2)), [int]("0x" + $bg.Substring(5,2))))
  $g.FillRectangle($brush, 0, 0, $w, $h)
  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Host "  Created: $path"
}

$root = "C:\Users\Kingsley\Documents\AppProjects\cura_cart\assets\images"

# --- 0.4 Medicine placeholders (200x200 with text) ---
$medDir = "$root\medicines"
$medicines = @(
  @{name="paracetamol"; bg="#E3F2FD"; fg="#1565C0"},
  @{name="vitamin_c"; bg="#FFF3E0"; fg="#E65100"},
  @{name="aspirin"; bg="#FCE4EC"; fg="#C62828"},
  @{name="omega_3"; bg="#E8F5E9"; fg="#2E7D32"},
  @{name="amoxicillin"; bg="#F3E5F5"; fg="#6A1B9A"},
  @{name="hydrocortisone"; bg="#FFF8E1"; fg="#F57F17"},
  @{name="salbutamol"; bg="#E0F7FA"; fg="#00838F"},
  @{name="chloramphenicol"; bg="#FBE9E7"; fg="#BF360C"}
)
Write-Host "Generating medicine placeholders..."
foreach ($m in $medicines) {
  $path = "$medDir\$($m.name).png"
  $display = $m.name -replace '_', ' '
  New-TextBitmap -path $path -w 200 -h 200 -bg $m.bg -fg $m.fg -text $display -fontSize 14
}

# --- 0.5 Illustration placeholders (300x300 with text) ---
$illDir = "$root\illustrations"
$illustrations = @(
  @{name="onboarding_1"; bg="#E0F7FA"; fg="#00695C"; text="Welcome\nto Cura Cart"},
  @{name="onboarding_2"; bg="#F3E5F5"; fg="#4A148C"; text="Browse\nMedicines"},
  @{name="onboarding_3"; bg="#FFF3E0"; fg="#E65100"; text="Fast\nDelivery"},
  @{name="empty_cart"; bg="#F5F5F5"; fg="#9E9E9E"; text="Cart\nis Empty"},
  @{name="empty_orders"; bg="#F5F5F5"; fg="#9E9E9E"; text="No\nOrders Yet"}
)
Write-Host "Generating illustration placeholders..."
foreach ($ill in $illustrations) {
  $path = "$illDir\$($ill.name).png"
  New-TextBitmap -path $path -w 300 -h 300 -bg $ill.bg -fg $ill.fg -text $ill.text -fontSize 18
}

# --- 0.6 Brand logo (teal rounded square with white medical cross) ---
Write-Host "Generating brand logo..."
$logoPath = "$root\brand\logo.png"
$size = 200
$cornerRadius = 32
$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'HighQuality'

# Fill teal background as rounded rectangle
$teal = [System.Drawing.Color]::FromArgb(0xFF, 0x34, 0xC6, 0xA0)
$bgBrush = New-Object System.Drawing.SolidBrush($teal)
$g.FillRectangle($bgBrush, 0, 0, $size, $size)
# Simple rounded corner approach: overpaint corners
$bgBrush2 = New-Object System.Drawing.SolidBrush($teal)
$g.FillPie($bgBrush2, 0, 0, $cornerRadius*2, $cornerRadius*2, 180, 90)
$g.FillPie($bgBrush2, $size - $cornerRadius*2, 0, $cornerRadius*2, $cornerRadius*2, 270, 90)
$g.FillPie($bgBrush2, 0, $size - $cornerRadius*2, $cornerRadius*2, $cornerRadius*2, 90, 90)
$g.FillPie($bgBrush2, $size - $cornerRadius*2, $size - $cornerRadius*2, $cornerRadius*2, $cornerRadius*2, 0, 90)

# Draw white medical cross (vertical bar + horizontal bar)
$white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$barW = 24
$barH = 64
# Vertical bar
$g.FillRectangle($white, ($size - $barW) / 2, ($size - $barH) / 2, $barW, $barH)
# Horizontal bar
$g.FillRectangle($white, ($size - $barH) / 2, ($size - $barW) / 2, $barH, $barW)

$g.Dispose()
$bmp.Save($logoPath, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Host "  Created: $logoPath"

Write-Host ""
Write-Host "All placeholders generated successfully!"
