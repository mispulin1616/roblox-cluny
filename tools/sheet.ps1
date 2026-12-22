# Slozi obrazky zviratek do jednoho prehledu
Add-Type -AssemblyName System.Drawing
$d="$PSScriptRoot\shots"; $fs=Get-ChildItem "$d\p_z*.jpeg" | Sort-Object Name
$n=400; $b=New-Object Drawing.Bitmap (6*$n),([Math]::Ceiling($fs.Count/6)*$n); $g=[Drawing.Graphics]::FromImage($b); $g.InterpolationMode='HighQualityBicubic'; $i=0
foreach($f in $fs){ $m=[Drawing.Image]::FromFile($f.FullName); $q=[Math]::Min($m.Width,$m.Height)
 $src=New-Object Drawing.Rectangle ([int](($m.Width-$q)/2)),([int](($m.Height-$q)/2)),$q,$q; $dst=New-Object Drawing.Rectangle (($i%6)*$n),([Math]::Floor($i/6)*$n),$n,$n
 $g.DrawImage($m,$dst,$src,[Drawing.GraphicsUnit]::Pixel); $m.Dispose(); $i++ }
$b.Save("$d\sheet.png"); $g.Dispose(); $b.Dispose()
