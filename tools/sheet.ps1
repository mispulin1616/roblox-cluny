# Slozi obrazky zviratek do jednoho prehledu
Add-Type -AssemblyName System.Drawing
$d="$PSScriptRoot\shots"; $fs=Get-ChildItem "$d\p_z*.jpeg" | Sort-Object Name
$n=460; $b=New-Object Drawing.Bitmap (5*$n),(3*$n); $g=[Drawing.Graphics]::FromImage($b); $g.InterpolationMode='HighQualityBicubic'; $i=0
foreach($f in $fs){ $m=[Drawing.Image]::FromFile($f.FullName); $q=[Math]::Min($m.Width,$m.Height)
 $src=New-Object Drawing.Rectangle ([int](($m.Width-$q)/2)),([int](($m.Height-$q)/2)),$q,$q; $dst=New-Object Drawing.Rectangle (($i%5)*$n),([Math]::Floor($i/5)*$n),$n,$n
 $g.DrawImage($m,$dst,$src,[Drawing.GraphicsUnit]::Pixel); $m.Dispose(); $i++ }
$b.Save("$d\sheet.png"); $g.Dispose(); $b.Dispose()
