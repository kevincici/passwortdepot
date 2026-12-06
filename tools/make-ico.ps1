# Baut eine Windows-taugliche .ico: kleine Größen als 32-bit-Bitmap (BMP/DIB), 256 px als PNG.
param([string]$Source, [string]$Out)
Add-Type -AssemblyName System.Drawing
$src = [System.Drawing.Image]::FromFile($Source)
$sizes = 16, 20, 24, 32, 40, 48, 64, 256
$entries = @()
foreach ($n in $sizes) {
  $bmp = New-Object System.Drawing.Bitmap $n, $n, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent); $g.DrawImage($src, 0, 0, $n, $n); $g.Dispose()
  if ($n -ge 256) {
    $ms = New-Object System.IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $data = $ms.ToArray()
  } else {
    $rect = New-Object System.Drawing.Rectangle 0, 0, $n, $n
    $bd = $bmp.LockBits($rect, 'ReadOnly', ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
    $stride = $bd.Stride; $raw = New-Object byte[] ($stride * $n)
    [System.Runtime.InteropServices.Marshal]::Copy($bd.Scan0, $raw, 0, $raw.Length); $bmp.UnlockBits($bd)
    $maskRow = [int]([Math]::Ceiling($n / 32.0) * 4)
    $ms = New-Object System.IO.MemoryStream; $w = New-Object System.IO.BinaryWriter $ms
    # BITMAPINFOHEADER
    $w.Write([int]40); $w.Write([int]$n); $w.Write([int]($n * 2)); $w.Write([int16]1); $w.Write([int16]32)
    $w.Write([int]0); $w.Write([int]($n * $n * 4 + $maskRow * $n)); $w.Write([int]0); $w.Write([int]0); $w.Write([int]0); $w.Write([int]0)
    # Farbdaten (BGRA), von unten nach oben
    for ($y = $n - 1; $y -ge 0; $y--) { $w.Write($raw, $y * $stride, $n * 4) }
    # AND-Maske (1 = transparent), von unten nach oben
    for ($y = $n - 1; $y -ge 0; $y--) {
      $row = New-Object byte[] $maskRow
      for ($x = 0; $x -lt $n; $x++) { if ($raw[$y * $stride + $x * 4 + 3] -lt 128) { $row[[int][Math]::Floor($x / 8)] = $row[[int][Math]::Floor($x / 8)] -bor (0x80 -shr ($x % 8)) } }
      $w.Write($row)
    }
    $w.Flush(); $data = $ms.ToArray()
  }
  $bmp.Dispose()
  $entries += ,@($n, $data)
}
$src.Dispose()
$buf = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter $buf
$bw.Write([int16]0); $bw.Write([int16]1); $bw.Write([int16]$entries.Count)
$offset = 6 + 16 * $entries.Count
foreach ($e in $entries) {
  $n = $e[0]; $d = $e[1]; $dim = if ($n -ge 256) { 0 } else { $n }
  $bw.Write([byte]$dim); $bw.Write([byte]$dim); $bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([int16]1); $bw.Write([int16]32); $bw.Write([int]$d.Length); $bw.Write([int]$offset)
  $offset += $d.Length
}
foreach ($e in $entries) { $bw.Write([byte[]]$e[1]) }
$bw.Flush(); [System.IO.File]::WriteAllBytes($Out, $buf.ToArray())
"geschrieben: $Out ($((Get-Item $Out).Length) Bytes)"
