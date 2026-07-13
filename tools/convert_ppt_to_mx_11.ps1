param(
  [Parameter(Mandatory = $true)]
  [string]$PptPath,

  [Parameter(Mandatory = $true)]
  [string]$OutRoot,

  [string]$ThanksTemplate = '.\저작물\5-1_매체+과학\5-1_매체+과학_9~10차시_PPT\수고.txt'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Web

function XmlAttr([string]$s) {
  return [System.Security.SecurityElement]::Escape($s)
}

function CleanText([string]$s) {
  $s = [System.Net.WebUtility]::HtmlDecode($s)
  $s = $s -replace '\s+', ' '
  return $s.Trim()
}

function Get-PageName([int]$n) {
  if ($n -ge 1 -and $n -le 4) { return ('도입{0}.txt' -f $n) }
  if ($n -ge 5 -and $n -le 9) { return ('활동_1-{0}.txt' -f ($n - 4)) }
  if ($n -ge 10 -and $n -le 18) { return ('활동_2-{0}.txt' -f ($n - 9)) }
  if ($n -eq 19) { return '마무리1.txt' }
  if ($n -eq 20) { return '수고.txt' }
  return ('slide_{0:D3}_mx.txt' -f $n)
}

function Get-OutputDir([string]$pptPath, [string]$outRoot) {
  $baseName = [System.IO.Path]::GetFileNameWithoutExtension($pptPath)
  $parent = [System.IO.DirectoryInfo]([System.IO.Path]::GetDirectoryName($pptPath))
  $normalizedOutRoot = $outRoot -replace '[\\/]+$', ''
  $outRootLeaf = Split-Path -Leaf $normalizedOutRoot

  if ($parent.Parent -and $parent.Parent.Name -eq '원고' -and $parent.Name -ne '원고') {
    if ($outRootLeaf -eq $parent.Name) {
      return (Join-Path $outRoot $baseName)
    }
    return (Join-Path (Join-Path $outRoot $parent.Name) $baseName)
  }

  return (Join-Path $outRoot $baseName)
}

function Get-RelMap($zip, [string]$relsPath) {
  $map = @{}
  $entry = $zip.GetEntry($relsPath)
  if (-not $entry) { return $map }

  $sr = [System.IO.StreamReader]::new($entry.Open())
  try {
    $relsXml = $sr.ReadToEnd()
  } finally {
    $sr.Dispose()
  }

  foreach ($r in [regex]::Matches($relsXml, '<Relationship[^>]*Id="([^"]+)"[^>]*Type="([^"]+)"[^>]*Target="([^"]+)"', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
    $map[$r.Groups[1].Value] = [PSCustomObject]@{
      Type = $r.Groups[2].Value
      Target = $r.Groups[3].Value
    }
  }
  return $map
}

function Resolve-Target([string]$target) {
  if ($target -like '../media/*') {
    return 'ppt/media/' + [System.IO.Path]::GetFileName($target)
  }
  return $target
}

function Get-Geometry([string]$block, [double]$scale) {
  $m = [regex]::Match($block, '<a:xfrm[^>]*>\s*<a:off x="(-?\d+)" y="(-?\d+)"/>\s*<a:ext cx="(\d+)" cy="(\d+)"/>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if (-not $m.Success) { return $null }
  return [PSCustomObject]@{
    X = [math]::Round(([double]$m.Groups[1].Value) * $scale, 2)
    Y = [math]::Round(([double]$m.Groups[2].Value) * $scale, 2)
    W = [math]::Round(([double]$m.Groups[3].Value) * $scale, 2)
    H = [math]::Round(([double]$m.Groups[4].Value) * $scale, 2)
  }
}

function Get-ShapePart([string]$block) {
  $m = [regex]::Match($block, '<p:spPr\b[\s\S]*?</p:spPr>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($m.Success) { return $m.Value }
  return ''
}

function Get-SolidColor([string]$block, [string]$fallback) {
  $srgb = [regex]::Match($block, '<a:solidFill>[\s\S]*?<a:srgbClr val="([0-9A-Fa-f]{6})"', [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($srgb.Success) { return ('#' + $srgb.Groups[1].Value.ToUpperInvariant()) }

  $scheme = [regex]::Match($block, '<a:solidFill>[\s\S]*?<a:schemeClr val="([^"]+)"', [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($scheme.Success) {
    switch ($scheme.Groups[1].Value) {
      'bg1' { return '#FFFFFF' }
      'tx1' { return '#000000' }
      default { return $fallback }
    }
  }
  return $fallback
}

function Get-LineColor([string]$block, [string]$fallback) {
  $ln = [regex]::Match($block, '<a:ln\b[\s\S]*?</a:ln>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if (-not $ln.Success) { return $fallback }
  if ($ln.Value -match '<a:noFill\s*/>') { return 'none' }
  return Get-SolidColor $ln.Value $fallback
}

function Get-RunColor([string]$block) {
  $run = [regex]::Match($block, '<a:rPr\b[\s\S]*?</a:rPr>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($run.Success) {
    $color = Get-SolidColor $run.Value ''
    if ($color) { return $color }
  }
  return '#000000'
}

function Get-FontSize([string]$block, [double]$y, [string]$text) {
  $m = [regex]::Match($block, '<a:rPr\b[^>]*\bsz="(\d+)"', [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($m.Success) {
    $pt = [double]$m.Groups[1].Value / 100.0
    $size = [int][math]::Round($pt * 1.33)
    if ($size -lt 14) { return 14 }
    if ($size -gt 44) { return 44 }
    return $size
  }
  if ($y -lt 110) { return 33 }
  if ($y -ge 110 -and $y -lt 230 -and $text.Length -gt 12) { return 36 }
  if ($text.Length -le 4) { return 32 }
  return 28
}

function Get-TextPayload([string]$block) {
  $paras = [System.Collections.Generic.List[string]]::new()
  foreach ($p in [regex]::Matches($block, '<a:p\b[\s\S]*?</a:p>', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
    $parts = [regex]::Matches($p.Value, '<a:t>(.*?)</a:t>', [System.Text.RegularExpressions.RegexOptions]::Singleline) |
      ForEach-Object { [System.Net.WebUtility]::HtmlDecode($_.Groups[1].Value) }
    $text = CleanText(($parts -join ''))
    if ($text.Length -gt 0) { $paras.Add($text) }
  }

  if ($paras.Count -eq 0) {
    return [PSCustomObject]@{ Plain = ''; Html = '' }
  }

  return [PSCustomObject]@{
    Plain = CleanText(($paras -join ' '))
    Html = ($paras -join '<br>')
  }
}

function Get-ImageData($zip, $imageCache, [string]$mediaPath) {
  if ($imageCache.ContainsKey($mediaPath)) { return $imageCache[$mediaPath] }

  $entry = $zip.GetEntry($mediaPath)
  if (-not $entry) { return $null }

  $ext = [System.IO.Path]::GetExtension($mediaPath).TrimStart('.').ToLowerInvariant()
  if ($ext -eq 'wdp') { return $null }

  $ms = [System.IO.MemoryStream]::new()
  $stream = $entry.Open()
  try {
    $stream.CopyTo($ms)
  } finally {
    $stream.Dispose()
  }

  $mime = if ($ext -eq 'jpg' -or $ext -eq 'jpeg') { 'image/jpeg' } elseif ($ext -eq 'gif') { 'image/gif' } else { 'image/png' }
  $imageCache[$mediaPath] = "data:$mime," + [Convert]::ToBase64String($ms.ToArray())
  return $imageCache[$mediaPath]
}

function Add-ImageCell($list, [ref]$id, [string]$dataUri, [double]$x, [double]$y, [double]$w, [double]$h, [string]$org) {
  if (-not $dataUri) { return }
  if ($w -le 0 -or $h -le 0) { return }
  $style = 'shape=image;verticalLabelPosition=bottom;labelBackgroundColor=default;verticalAlign=top;imageAspect=0;aspect=fixed;image=' + $dataUri + ';'
  $cell = '<mxCell id="Image{0}" value="" style="{1}" vertex="1" type="Image" org="{2}" parent="1"><mxGeometry x="{3}" y="{4}" width="{5}" height="{6}" as="geometry"/></mxCell>' -f $id.Value, (XmlAttr $style), (XmlAttr $org), $x, $y, $w, $h
  $list.Add($cell)
  $id.Value++
}

function Add-ShapeCell($list, [ref]$id, [double]$x, [double]$y, [double]$w, [double]$h, [string]$fill, [string]$stroke, [double]$strokeWidth, [bool]$rounded) {
  if ($w -le 0 -or $h -le 0) { return }
  if (-not $fill) { $fill = 'none' }
  if (-not $stroke) { $stroke = 'none' }
  if ($stroke -eq 'none') { $strokeWidth = 0 }
  if ($strokeWidth -le 0 -and $stroke -ne 'none') { $strokeWidth = 1 }
  $roundedFlag = if ($rounded) { '1' } else { '0' }
  $arcSize = if ($rounded) { 68 } else { 0 }
  $style = "rSize=0;fillColor=$fill;strokeColor=$stroke;align=center;spacing=0;fontSize=14;fontColor=#000000;strokeWidth=$strokeWidth;allowArrows=0;connectable=0;absoluteArcSize=1;arcSize=$arcSize;shape=standardShape;rounded=$roundedFlag;container=0;"
  $cell = '<mxCell id="{0}" value="" style="{1}" vertex="1" type="StandardShapes" editFirst="1" org="StdSh{0}" parent="1"><mxGeometry x="{2}" y="{3}" width="{4}" height="{5}" as="geometry"/></mxCell>' -f $id.Value, (XmlAttr $style), $x, $y, $w, $h
  $list.Add($cell)
  $id.Value++
}

function Add-TextCell($list, [ref]$id, [string]$htmlText, [double]$x, [double]$y, [double]$w, [double]$h, [string]$type, [int]$fontSize, [string]$color, [string]$family, [string]$align) {
  if (-not $htmlText) { return }
  $shape = if ($type -eq 'Title') { 'title' } else { 'text' }
  $style = "text;html=1;langAttribute=ko-KR;fontSize=$fontSize;strokeColor=none;fillColor=none;spacing=2;fontStyle=0;align=$align;verticalAlign=middle;whiteSpace=wrap;rounded=0;isActivity=0;autosize=0;fontColor=$color;fontFamily=$family;allowArrows=0;connectable=0;shape=$shape;fontSource=https%3A%2F%2Ffonts.googleapis.com%2Fcss%3Ffamily%3D$family;"
  $value = XmlAttr("<div>$htmlText</div>")
  $cell = '<mxCell id="{0}" value="{1}" style="{2}" vertex="1" type="{3}" editFirst="1" org="{3}{0}" parent="1"><mxGeometry x="{4}" y="{5}" width="{6}" height="{7}" as="geometry"/></mxCell>' -f $id.Value, $value, (XmlAttr $style), $type, $x, $y, $w, $h
  $list.Add($cell)
  $id.Value++
}

function Looks-LikeAnswer([string]$text, [double]$y, [string]$color) {
  if ($color -in @('#0066CC', '#0070C0', '#0033CC', '#00A2E8')) { return $true }
  if ($y -lt 250) { return $false }
  return ($text -match '(것이다|것입니다|알 수 있다|알 수 있습니다|환경|생김새|생활 모습|바다|육지|숲|고사리|산호|물고기|나무)')
}

$ppt = Resolve-Path -LiteralPath $PptPath
$outDir = Get-OutputDir $ppt.Path $OutRoot
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$zip = [System.IO.Compression.ZipFile]::OpenRead($ppt.Path)
$imageCache = @{}

try {
  $presEntry = $zip.GetEntry('ppt/presentation.xml')
  $sr = [System.IO.StreamReader]::new($presEntry.Open())
  try {
    $presXml = $sr.ReadToEnd()
  } finally {
    $sr.Dispose()
  }

  $size = [regex]::Match($presXml, '<p:sldSz cx="(\d+)" cy="(\d+)"')
  $slideCx = [double]$size.Groups[1].Value
  $slideCy = [double]$size.Groups[2].Value
  $scale = 1000.0 / $slideCx
  $slideW = [math]::Round($slideCx * $scale, 2)
  $slideH = [math]::Round($slideCy * $scale, 2)

  $slides = $zip.Entries |
    Where-Object { $_.FullName -match '^ppt/slides/slide\d+\.xml$' } |
    Sort-Object { [int]([regex]::Match($_.FullName, 'slide(\d+)\.xml').Groups[1].Value) }

  $created = @()

  foreach ($slideEntry in $slides) {
    $slideNo = [int]([regex]::Match($slideEntry.FullName, 'slide(\d+)\.xml').Groups[1].Value)
    $name = Get-PageName $slideNo

    if ($slideNo -eq 20 -and (Test-Path -LiteralPath $ThanksTemplate)) {
      $templatePath = Resolve-Path -LiteralPath $ThanksTemplate
      $targetPath = Join-Path $outDir $name
      Copy-Item -LiteralPath $templatePath.Path -Destination $targetPath -Force
      $created += [PSCustomObject]@{ Slide = $slideNo; File = $name; Cells = 'template'; KB = [math]::Round((Get-Item -LiteralPath $targetPath).Length / 1KB, 1) }
      continue
    }

    $sr = [System.IO.StreamReader]::new($slideEntry.Open())
    try {
      $xml = $sr.ReadToEnd()
    } finally {
      $sr.Dispose()
    }

    $relMap = Get-RelMap $zip "ppt/slides/_rels/slide$slideNo.xml.rels"

    $baseCells = [System.Collections.Generic.List[string]]::new()
    $imageCells = [System.Collections.Generic.List[string]]::new()
    $shapeCells = [System.Collections.Generic.List[string]]::new()
    $textCells = [System.Collections.Generic.List[string]]::new()
    $baseCells.Add('<mxCell id="0"/>')
    $baseCells.Add('<mxCell id="1" parent="0"/>')
    $id = 2

    foreach ($pic in [regex]::Matches($xml, '<p:pic\b[\s\S]*?</p:pic>', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
      $block = $pic.Value
      $embed = [regex]::Match($block, 'r:embed="([^"]+)"')
      $geom = Get-Geometry $block $scale
      if (-not $embed.Success -or -not $geom) { continue }

      # The project forbids a single full-slide image. Other wide decorative strips are allowed.
      if ($geom.W -gt ($slideW - 5) -and $geom.H -gt ($slideH - 5)) { continue }

      $rid = $embed.Groups[1].Value
      if (-not $relMap.ContainsKey($rid)) { continue }
      $mediaPath = Resolve-Target $relMap[$rid].Target
      $dataUri = Get-ImageData $zip $imageCache $mediaPath
      Add-ImageCell $imageCells ([ref]$id) $dataUri $geom.X $geom.Y $geom.W $geom.H ([System.IO.Path]::GetFileNameWithoutExtension($mediaPath))
    }

    foreach ($sp in [regex]::Matches($xml, '<p:sp\b[\s\S]*?</p:sp>', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
      $block = $sp.Value
      $spPr = Get-ShapePart $block
      $geom = Get-Geometry $spPr $scale
      if (-not $geom) { continue }
      if ($geom.W -lt 1 -or $geom.H -lt 1) { continue }

      $payload = Get-TextPayload $block
      $prst = [regex]::Match($spPr, '<a:prstGeom prst="([^"]+)"').Groups[1].Value
      $hasNoFill = [regex]::IsMatch($spPr, '<a:noFill\s*/>')
      $fill = if ($hasNoFill) { '' } else { Get-SolidColor $spPr '' }
      $stroke = Get-LineColor $spPr ''
      $lineMatch = [regex]::Match($spPr, '<a:ln\b[^>]*\sw="(\d+)"', [System.Text.RegularExpressions.RegexOptions]::Singleline)
      $strokeWidth = if ($lineMatch.Success) { [math]::Max(1, [math]::Round(([double]$lineMatch.Groups[1].Value) / 12700.0, 1)) } else { 1 }
      $hasVisibleShape = ($fill -or ($stroke -and $stroke -ne 'none')) -and -not ($payload.Plain.Length -gt 0 -and $hasNoFill)

      if ($hasVisibleShape) {
        Add-ShapeCell $shapeCells ([ref]$id) $geom.X $geom.Y $geom.W $geom.H $fill $stroke $strokeWidth ($prst -eq 'roundRect')
      }

      if ($payload.Plain.Length -eq 0) { continue }
      if ($payload.Plain -match '^[\(\)\[\],\.\:／/]+$') { continue }

      $color = Get-RunColor $block
      $isSmallBadge = ($payload.Plain -match '^(도입|활동|마무리|[123])$' -and $geom.Y -lt 120)
      $isTopTitle = ($geom.Y -lt 115 -and $geom.W -gt 220)
      $type = if ($isSmallBadge -or $isTopTitle) { 'Title' } else { 'Text' }
      $fontSize = Get-FontSize $block $geom.Y $payload.Plain
      if ($isSmallBadge -and $payload.Plain -match '^[123]$') { $fontSize = 32 }
      if ($isSmallBadge -and $payload.Plain -notmatch '^[123]$') { $fontSize = 20 }
      if ($isTopTitle) { $fontSize = [math]::Max(30, $fontSize) }
      $family = if ($isSmallBadge) { 'TmoneyRoundWindExtraBold' } elseif ($isTopTitle -or ($geom.Y -lt 230 -and $geom.W -gt 500)) { 'SUIT-SemiBold' } else { 'SUIT-Medium' }
      if ($isSmallBadge -and $payload.Plain -match '^[123]$') { $color = '#FFFF33' }
      elseif ($isSmallBadge) { $color = '#FFFFFF' }
      elseif (Looks-LikeAnswer $payload.Plain $geom.Y $color) { $color = '#0066CC' }

      $align = if ($block -match 'algn="ctr"' -or ($payload.Plain.Length -le 6 -and $geom.W -lt 360)) { 'center' } else { 'left' }
      Add-TextCell $textCells ([ref]$id) $payload.Html $geom.X $geom.Y $geom.W $geom.H $type $fontSize $color $family $align
    }

    $cells = [System.Collections.Generic.List[string]]::new()
    $cells.AddRange($baseCells)
    $cells.AddRange($imageCells)
    $cells.AddRange($shapeCells)
    $cells.AddRange($textCells)
    $cells.Add(('<mxCell id="{0}" type="ShowAnswer" org="ShAns1" parent="1"/>' -f $id)); $id++
    $cells.Add(('<mxCell id="{0}" type="ResetButton" org="RsBtn1" parent="1"/>' -f $id)); $id++
    $cells.Add(('<mxCell id="{0}" type="CompletionProgress" org="Prgss1" parent="1"/>' -f $id)); $id++

    $mx = '<mxGraphModel><root>' + ($cells -join '') + '</root></mxGraphModel>'
    $encoded = [System.Web.HttpUtility]::UrlEncode($mx).Replace('+', '%20')
    [System.IO.File]::WriteAllText((Join-Path $outDir $name), $encoded, [System.Text.UTF8Encoding]::new($false))
    $created += [PSCustomObject]@{ Slide = $slideNo; File = $name; Cells = $cells.Count; KB = [math]::Round($encoded.Length / 1KB, 1) }
  }

  $created
} finally {
  $zip.Dispose()
}



