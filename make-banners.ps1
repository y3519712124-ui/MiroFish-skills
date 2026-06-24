Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"
$Root = "C:\Users\Admin\Desktop\MiroFish skills"

function C([int]$R, [int]$G, [int]$B, [int]$A = 255) {
  [System.Drawing.Color]::FromArgb($A, $R, $G, $B)
}

function Font([string[]]$Names, [float]$Size, [System.Drawing.FontStyle]$Style = [System.Drawing.FontStyle]::Regular) {
  foreach ($name in $Names) {
    try {
      $font = New-Object System.Drawing.Font -ArgumentList @($name, $Size, $Style)
      if ($font.Name -ne "Microsoft Sans Serif") { return $font }
      $font.Dispose()
    } catch {}
  }
  New-Object System.Drawing.Font -ArgumentList @("Arial", $Size, $Style)
}

function Path-RoundRect([float]$X, [float]$Y, [float]$W, [float]$H, [float]$R) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $R * 2
  $p.AddArc($X, $Y, $d, $d, 180, 90)
  $p.AddArc($X + $W - $d, $Y, $d, $d, 270, 90)
  $p.AddArc($X + $W - $d, $Y + $H - $d, $d, $d, 0, 90)
  $p.AddArc($X, $Y + $H - $d, $d, $d, 90, 90)
  $p.CloseFigure()
  $p
}

function Fill-RoundRect($G, [float]$X, [float]$Y, [float]$W, [float]$H, [float]$R, $Fill, $Stroke = $null, [float]$StrokeWidth = 1) {
  $p = Path-RoundRect $X $Y $W $H $R
  if ($Fill.A -gt 0) {
    $b = New-Object System.Drawing.SolidBrush $Fill
    $G.FillPath($b, $p)
    $b.Dispose()
  }
  if ($null -ne $Stroke) {
    $pen = New-Object System.Drawing.Pen $Stroke, $StrokeWidth
    $G.DrawPath($pen, $p)
    $pen.Dispose()
  }
  $p.Dispose()
}

function Draw-Centered($G, [string]$Text, $Font, $Brush, [float]$X, [float]$Y, [float]$W, [float]$H) {
  $fmt = New-Object System.Drawing.StringFormat
  $fmt.Alignment = [System.Drawing.StringAlignment]::Center
  $fmt.LineAlignment = [System.Drawing.StringAlignment]::Center
  $fmt.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter
  $G.DrawString($Text, $Font, $Brush, [System.Drawing.RectangleF]::new($X, $Y, $W, $H), $fmt)
  $fmt.Dispose()
}

function Draw-Badge($G, [string]$Text, [float]$X, [float]$Y, $Font, $TextBrush) {
  $s = $G.MeasureString($Text, $Font)
  $w = [Math]::Ceiling($s.Width) + 30
  Fill-RoundRect $G $X $Y $w 34 17 (C 232 247 254) (C 185 224 240) 1
  $G.DrawString($Text, $Font, $TextBrush, ($X + 15), ($Y + 7))
  $w
}

function Draw-Shield($G, [string]$Left, [string]$Right, [float]$X, [float]$Y, $Font) {
  $lw = [Math]::Ceiling($G.MeasureString($Left, $Font).Width) + 18
  $rw = [Math]::Ceiling($G.MeasureString($Right, $Font).Width) + 18
  $b1 = New-Object System.Drawing.SolidBrush (C 54 61 74)
  $b2 = New-Object System.Drawing.SolidBrush (C 20 137 190)
  $tb = New-Object System.Drawing.SolidBrush (C 255 255 255)
  $p1 = Path-RoundRect $X $Y $lw 26 4
  $p2 = Path-RoundRect ($X + $lw - 2) $Y ($rw + 2) 26 4
  $G.FillPath($b1, $p1)
  $G.FillPath($b2, $p2)
  $G.DrawString($Left, $Font, $tb, ($X + 9), ($Y + 5))
  $G.DrawString($Right, $Font, $tb, ($X + $lw + 7), ($Y + 5))
  $p1.Dispose(); $p2.Dispose(); $b1.Dispose(); $b2.Dispose(); $tb.Dispose()
  $lw + $rw
}

function Draw-Wordmark($G, [float]$X, [float]$Y, $TitleFont, $InkBrush, $BlueBrush) {
  $left = "MiroFish"
  $right = "Skills"
  $G.DrawString($left, $TitleFont, $InkBrush, $X, $Y)
  $mw = $G.MeasureString($left, $TitleFont).Width
  $G.DrawString($right, $TitleFont, $BlueBrush, ($X + $mw + 10), $Y)
}

function Measure-Wordmark($G, $TitleFont) {
  $G.MeasureString("MiroFish", $TitleFont).Width + 10 + $G.MeasureString("Skills", $TitleFont).Width
}

function Draw-Lockup($G, [float]$CenterX, [float]$TopY, [float]$LogoScale, $TitleFont, $InkBrush, $BlueBrush) {
  $logoW = 449 * $LogoScale
  $logoH = 206 * $LogoScale
  $wordW = Measure-Wordmark $G $TitleFont
  $gap1 = 34
  $gap2 = 34
  $sepW = 3
  $totalW = $logoW + $gap1 + $sepW + $gap2 + $wordW
  $left = $CenterX - ($totalW / 2)
  $logoCx = $left + (315 * $LogoScale)
  $logoCy = $TopY + (98 * $LogoScale)
  $sepX = $left + $logoW + $gap1
  $wordX = $sepX + $sepW + $gap2
  $wordY = $TopY + (($logoH - 82) / 2) - 6

  Draw-FishLogo $G $logoCx $logoCy $LogoScale
  $sep = New-Object System.Drawing.Pen (C 203 229 239), 3
  $G.DrawLine($sep, $sepX, ($TopY + 28), $sepX, ($TopY + $logoH - 28))
  $sep.Dispose()
  Draw-Wordmark $G $wordX $wordY $TitleFont $InkBrush $BlueBrush

  @{
    Left = $left
    Right = ($left + $totalW)
    Bottom = ($TopY + $logoH)
    WordX = $wordX
    WordY = $wordY
  }
}

function Draw-BadgeRow($G, [string[]]$Items, [float]$Y, $Font, $TextBrush, [int]$CanvasW) {
  $gap = 12
  $total = 0
  $widths = @()
  foreach ($item in $Items) {
    $w = [Math]::Ceiling($G.MeasureString($item, $Font).Width) + 30
    $widths += $w
    $total += $w
  }
  $total += $gap * ([Math]::Max(0, $Items.Count - 1))
  $x = ($CanvasW - $total) / 2
  for ($i = 0; $i -lt $Items.Count; $i++) {
    Draw-Badge $G $Items[$i] $x $Y $Font $TextBrush | Out-Null
    $x += $widths[$i] + $gap
  }
}

function Draw-Network($G, [int]$W, [int]$H) {
  $rand = New-Object System.Random 42
  $nodes = @()
  for ($i = 0; $i -lt 72; $i++) {
    $nodes += ,@($rand.Next(70, $W - 70), $rand.Next(55, $H - 55))
  }
  $line = New-Object System.Drawing.Pen (C 81 150 190 12), 1
  $dot = New-Object System.Drawing.SolidBrush (C 67 137 178 24)
  for ($i = 0; $i -lt $nodes.Count; $i++) {
    $x = $nodes[$i][0]; $y = $nodes[$i][1]
    for ($j = $i + 1; $j -lt [Math]::Min($i + 4, $nodes.Count); $j++) {
      $x2 = $nodes[$j][0]; $y2 = $nodes[$j][1]
      $d = (($x - $x2) * ($x - $x2) + ($y - $y2) * ($y - $y2))
      if ($d -lt 26000) { $G.DrawLine($line, $x, $y, $x2, $y2) }
    }
    $G.FillEllipse($dot, ($x - 2), ($y - 2), 4, 4)
  }
  $line.Dispose(); $dot.Dispose()
}

function Draw-FishLogo($G, [float]$Cx, [float]$Cy, [float]$S) {
  $shadow = New-Object System.Drawing.SolidBrush (C 21 96 140 26)
  $G.FillEllipse($shadow, ($Cx - 182 * $S), ($Cy - 98 * $S), (384 * $S), (206 * $S))
  $shadow.Dispose()

  $lens = [System.Drawing.RectangleF]::new(($Cx - 38 * $S), ($Cy - 86 * $S), (172 * $S), (172 * $S))
  $lb = New-Object System.Drawing.Drawing2D.LinearGradientBrush $lens, (C 240 250 255), (C 198 226 240), 135
  $G.FillEllipse($lb, $lens)
  $lb.Dispose()
  $p1 = New-Object System.Drawing.Pen (C 115 157 187), (6 * $S)
  $p2 = New-Object System.Drawing.Pen (C 201 228 242), (3 * $S)
  $G.DrawEllipse($p1, $lens)
  $G.DrawEllipse($p2, ($lens.X + 10 * $S), ($lens.Y + 10 * $S), ($lens.Width - 20 * $S), ($lens.Height - 20 * $S))
  $p1.Dispose(); $p2.Dispose()

  $shine = New-Object System.Drawing.Pen (C 255 255 255 135), (10 * $S)
  $G.DrawLine($shine, ($Cx - 3 * $S), ($Cy - 58 * $S), ($Cx + 90 * $S), ($Cy - 8 * $S))
  $G.DrawLine($shine, ($Cx + 12 * $S), ($Cy - 78 * $S), ($Cx + 118 * $S), ($Cy - 21 * $S))
  $shine.Dispose()

  $swarm = New-Object System.Drawing.SolidBrush (C 59 134 173 188)
  for ($row = 0; $row -lt 5; $row++) {
    $count = 3 + $row
    for ($i = 0; $i -lt $count; $i++) {
      $x = $Cx + (12 + $i * 23 + $row * 5) * $S
      $y = $Cy + (-42 + $row * 20 - $i * 2) * $S
      $tri = @(
        [System.Drawing.PointF]::new($x, $y),
        [System.Drawing.PointF]::new(($x + 17 * $S), ($y - 6 * $S)),
        [System.Drawing.PointF]::new(($x + 17 * $S), ($y + 6 * $S))
      )
      $G.FillPolygon($swarm, $tri)
    }
  }
  $swarm.Dispose()

  $body = New-Object System.Drawing.Drawing2D.GraphicsPath
  $body.StartFigure()
  $body.AddBezier(
    [System.Drawing.PointF]::new(($Cx - 218 * $S), ($Cy + 2 * $S)),
    [System.Drawing.PointF]::new(($Cx - 166 * $S), ($Cy - 70 * $S)),
    [System.Drawing.PointF]::new(($Cx - 82 * $S), ($Cy - 52 * $S)),
    [System.Drawing.PointF]::new(($Cx - 48 * $S), ($Cy - 8 * $S))
  )
  $body.AddBezier(
    [System.Drawing.PointF]::new(($Cx - 87 * $S), ($Cy + 47 * $S)),
    [System.Drawing.PointF]::new(($Cx - 164 * $S), ($Cy + 64 * $S)),
    [System.Drawing.PointF]::new(($Cx - 218 * $S), ($Cy + 2 * $S)),
    [System.Drawing.PointF]::new(($Cx - 218 * $S), ($Cy + 2 * $S))
  )
  $body.CloseFigure()
  $bb = New-Object System.Drawing.Drawing2D.LinearGradientBrush ([System.Drawing.RectangleF]::new(($Cx - 225 * $S), ($Cy - 78 * $S), (190 * $S), (150 * $S))), (C 31 123 182), (C 115 199 219), 20
  $G.FillPath($bb, $body)
  $bb.Dispose()
  $outline = New-Object System.Drawing.Pen (C 35 88 136 180), (2 * $S)
  $G.DrawPath($outline, $body)
  $outline.Dispose(); $body.Dispose()

  $tailBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush ([System.Drawing.RectangleF]::new(($Cx - 292 * $S), ($Cy - 72 * $S), (96 * $S), (146 * $S))), (C 28 104 170), (C 62 169 205), 45
  $tailTop = @(
    [System.Drawing.PointF]::new(($Cx - 214 * $S), ($Cy + 2 * $S)),
    [System.Drawing.PointF]::new(($Cx - 292 * $S), ($Cy - 58 * $S)),
    [System.Drawing.PointF]::new(($Cx - 260 * $S), ($Cy - 4 * $S))
  )
  $tailBottom = @(
    [System.Drawing.PointF]::new(($Cx - 214 * $S), ($Cy + 3 * $S)),
    [System.Drawing.PointF]::new(($Cx - 292 * $S), ($Cy + 62 * $S)),
    [System.Drawing.PointF]::new(($Cx - 260 * $S), ($Cy + 8 * $S))
  )
  $G.FillPolygon($tailBrush, $tailTop)
  $G.FillPolygon($tailBrush, $tailBottom)
  $tailBrush.Dispose()

  $fin = New-Object System.Drawing.SolidBrush (C 22 104 173 160)
  $finPts = @(
    [System.Drawing.PointF]::new(($Cx - 135 * $S), ($Cy + 15 * $S)),
    [System.Drawing.PointF]::new(($Cx - 188 * $S), ($Cy + 58 * $S)),
    [System.Drawing.PointF]::new(($Cx - 119 * $S), ($Cy + 42 * $S))
  )
  $G.FillPolygon($fin, $finPts)
  $fin.Dispose()

  $eyeWhite = New-Object System.Drawing.SolidBrush (C 255 255 255 238)
  $eyeDark = New-Object System.Drawing.SolidBrush (C 26 65 102)
  $G.FillEllipse($eyeWhite, ($Cx - 142 * $S), ($Cy - 23 * $S), (18 * $S), (18 * $S))
  $G.FillEllipse($eyeDark, ($Cx - 136 * $S), ($Cy - 17 * $S), (7 * $S), (7 * $S))
  $eyeWhite.Dispose(); $eyeDark.Dispose()
}

function Chinese-Line() {
  -join @(
    [char]0x5c06, " MiroFish ", [char]0x5f0f, [char]0x672a, [char]0x6765,
    [char]0x63a8, [char]0x6f14, [char]0x80fd, [char]0x529b,
    [char]0x84b8, [char]0x998f, [char]0x6210, [char]0x53ef,
    [char]0x590d, [char]0x7528, [char]0x6280, [char]0x80fd
  )
}

function New-Banner([string]$Path, [int]$W, [int]$H, [string]$Kind) {
  $bmp = New-Object System.Drawing.Bitmap $W, $H
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

  $rect = [System.Drawing.Rectangle]::new(0, 0, $W, $H)
  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, (C 255 255 255), (C 238 248 253), 90
  $g.FillRectangle($bg, $rect)
  $bg.Dispose()

  $mist = New-Object System.Drawing.SolidBrush (C 225 244 252 135)
  $g.FillEllipse($mist, -220, -220, 620, 620)
  $g.FillEllipse($mist, ($W - 360), ($H - 270), 620, 520)
  $mist.Dispose()
  Draw-Network $g $W $H

  $title = Font @("Segoe UI Semibold", "Segoe UI", "Arial") $(if ($Kind -eq "social") { 58 } else { 56 }) ([System.Drawing.FontStyle]::Bold)
  $subtitle = Font @("Bahnschrift", "Segoe UI", "Arial") $(if ($Kind -eq "social") { 23 } else { 21 })
  $cnFont = Font @("Noto Sans SC", "Microsoft YaHei UI", "Microsoft YaHei", "Segoe UI") $(if ($Kind -eq "social") { 20 } else { 19 })
  $small = Font @("Bahnschrift", "Segoe UI", "Arial") 15
  $badge = Font @("Segoe UI Semibold", "Segoe UI", "Arial") 16 ([System.Drawing.FontStyle]::Bold)
  $shield = Font @("Arial", "Segoe UI") 13 ([System.Drawing.FontStyle]::Bold)

  $ink = New-Object System.Drawing.SolidBrush (C 91 94 108)
  $muted = New-Object System.Drawing.SolidBrush (C 80 111 130)
  $blue = New-Object System.Drawing.SolidBrush (C 28 117 168)
  $bright = New-Object System.Drawing.SolidBrush (C 20 98 144)
  $cn = Chinese-Line

  if ($Kind -eq "social") {
    $lockup = Draw-Lockup $g ($W / 2) 96 0.9 $title $ink $blue
    Draw-Centered $g "MiroFish-style prediction workflows" $subtitle $muted 190 304 ($W - 380) 32
    Draw-Centered $g $cn $cnFont $bright 190 344 ($W - 380) 32

    Draw-BadgeRow $g @("Codex", "Claude Code", "OpenClaw", "Hermes", "Graph-backed", "Forecast-ready") 420 $badge $bright $W
    Draw-Centered $g "Seed -> Ontology -> Graph -> Simulation -> Report -> Interviews" $small $muted 170 500 ($W - 340) 28
    $caption = Font @("Noto Sans SC", "Microsoft YaHei UI", "Segoe UI") 15
    Draw-Centered $g "open-source ready skill package" $caption $bright 170 548 ($W - 340) 28
    $caption.Dispose()
  } else {
    $lockup = Draw-Lockup $g ($W / 2) 66 0.88 $title $ink $blue
    Draw-Centered $g "Multi-agent prediction workflows for AI agents" $subtitle $muted 280 252 ($W - 560) 30
    Draw-Centered $g $cn $cnFont $bright 280 286 ($W - 560) 30

    Draw-BadgeRow $g @("Codex", "Claude Code", "OpenClaw", "Hermes") 346 $badge $bright $W
    Draw-Centered $g "Seed -> Ontology -> Graph -> Simulation -> Report -> Interviews" $small $muted 280 414 ($W - 560) 28
    $caption = Font @("Noto Sans SC", "Microsoft YaHei UI", "Segoe UI") 15
    Draw-Centered $g "open-source ready skill package" $caption $bright 280 448 ($W - 560) 28
    $caption.Dispose()
  }

  $ink.Dispose(); $muted.Dispose(); $blue.Dispose(); $bright.Dispose()
  $title.Dispose(); $subtitle.Dispose(); $cnFont.Dispose(); $small.Dispose(); $badge.Dispose(); $shield.Dispose()
  $bmp.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}

New-Banner (Join-Path $Root "mirofish-skills-github-social-v2.png") 1280 640 "social"
New-Banner (Join-Path $Root "mirofish-skills-readme-banner-v2.png") 1600 520 "readme"

"Generated:"
"- $(Join-Path $Root "mirofish-skills-github-social-v2.png")"
"- $(Join-Path $Root "mirofish-skills-readme-banner-v2.png")"
