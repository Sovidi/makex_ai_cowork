param(
  [Parameter(Mandatory = $true)]
  [string]$PptPath,

  [Parameter(Mandatory = $true)]
  [string]$OutRoot
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Web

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

function Get-PageName([int]$n) {
  if ($n -eq 1) { return '학습주제.txt' }
  if ($n -ge 2 -and $n -le 5) { return ('도입{0}.txt' -f ($n - 1)) }
  if ($n -ge 6 -and $n -le 11) { return ('활동_1-{0}.txt' -f ($n - 5)) }
  if ($n -ge 12 -and $n -le 19) { return ('활동_2-{0}.txt' -f ($n - 11)) }
  if ($n -ge 20 -and $n -le 40) { return ('활동_3-{0}.txt' -f ($n - 19)) }
  if ($n -ge 41 -and $n -le 42) { return ('마무리{0}.txt' -f ($n - 40)) }
  if ($n -eq 43) { return '수고.txt' }
  return ('slide_{0:D3}_mx.txt' -f $n)
}

function XmlAttr([string]$s) {
  return [System.Security.SecurityElement]::Escape($s)
}

function CleanText([string]$s) {
  $s = [System.Net.WebUtility]::HtmlDecode($s)
  $s = $s -replace '\s+', ' '
  return $s.Trim()
}

function Get-FirstMatch([string]$text, [string]$pattern) {
  $m = [regex]::Match($text, $pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($m.Success) { return $m }
  return $null
}

$ppt = Resolve-Path -LiteralPath $PptPath
$outDir = Get-OutputDir $ppt.Path $OutRoot
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$zip = [System.IO.Compression.ZipFile]::OpenRead($ppt.Path)
$imageCache = @{}

try {
  $presEntry = $zip.GetEntry('ppt/presentation.xml')
  $sr = [System.IO.StreamReader]::new($presEntry.Open())
  $presXml = $sr.ReadToEnd()
  $sr.Close()

  $size = [regex]::Match($presXml, '<p:sldSz cx="(\d+)" cy="(\d+)"')
  $slideCx = [double]$size.Groups[1].Value
  $scale = 1000.0 / $slideCx

  $slides = $zip.Entries |
    Where-Object { $_.FullName -match '^ppt/slides/slide\d+\.xml$' } |
    Sort-Object { [int]([regex]::Match($_.FullName, 'slide(\d+)\.xml').Groups[1].Value) }

  $created = @()

  foreach ($slideEntry in $slides) {
    $slideNo = [int]([regex]::Match($slideEntry.FullName, 'slide(\d+)\.xml').Groups[1].Value)
    $sr = [System.IO.StreamReader]::new($slideEntry.Open())
    $xml = $sr.ReadToEnd()
    $sr.Close()

    $relsPath = "ppt/slides/_rels/slide$slideNo.xml.rels"
    $relMap = @{}
    $relsEntry = $zip.GetEntry($relsPath)
    if ($relsEntry) {
      $sr = [System.IO.StreamReader]::new($relsEntry.Open())
      $relsXml = $sr.ReadToEnd()
      $sr.Close()
      foreach ($r in [regex]::Matches($relsXml, '<Relationship[^>]*Id="([^"]+)"[^>]*Target="([^"]+)"', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
        $rid = $r.Groups[1].Value
        $target = $r.Groups[2].Value
        if ($target -like '../media/*') {
          $relMap[$rid] = 'ppt/media/' + [System.IO.Path]::GetFileName($target)
        }
      }
    }

    $baseCells = [System.Collections.Generic.List[string]]::new()
    $imageCells = [System.Collections.Generic.List[string]]::new()
    $shapeCells = [System.Collections.Generic.List[string]]::new()
    $textCells = [System.Collections.Generic.List[string]]::new()
    $baseCells.Add('<mxCell id="0"/>')
    $baseCells.Add('<mxCell id="1" parent="0"/>')
    $id = 2

    foreach ($sp in [regex]::Matches($xml, '<p:sp[\s\S]*?</p:sp>')) {
      $block = $sp.Value
      $texts = [regex]::Matches($block, '<a:t>(.*?)</a:t>', [System.Text.RegularExpressions.RegexOptions]::Singleline) |
        ForEach-Object { [System.Net.WebUtility]::HtmlDecode($_.Groups[1].Value) }
      $text = CleanText(($texts -join ''))
      $geom = Get-FirstMatch $block '<a:off x="(-?\d+)" y="(-?\d+)"/>\s*<a:ext cx="(\d+)" cy="(\d+)"/>'
      if (-not $geom) { continue }

      $x = [math]::Round(([double]$geom.Groups[1].Value) * $scale, 2)
      $y = [math]::Round(([double]$geom.Groups[2].Value) * $scale, 2)
      $w = [math]::Round(([double]$geom.Groups[3].Value) * $scale, 2)
      $h = [math]::Round(([double]$geom.Groups[4].Value) * $scale, 2)
      if ($w -lt 1 -or $h -lt 1) { continue }

      if ($text.Length -gt 0) {
        $isTitle = ($y -lt 115 -and $w -gt 250) -or ($text -match '^(학습 주제|검색 경험 나누기|검색 도구에서|통합|상황에 맞게|학습 내용 정리하기)')
        $fontSize = if ($isTitle) { 33 } elseif ($text.Length -le 3) { 26 } else { 32 }
        $fontFamily = if ($isTitle) { 'SUIT-SemiBold' } else { 'SUIT-Medium' }
        $fontColor = if ($text -match '^(활동|문제|검색어|검색 항목|이유)$') { '#3399FF' } else { '#000000' }
        $type = if ($isTitle) { 'Title' } else { 'Text' }
        $shape = if ($isTitle) { 'title' } else { 'text' }
        $style = "text;html=1;langAttribute=ko-KR;fontSize=$fontSize;strokeColor=none;fillColor=none;spacing=2;fontStyle=0;align=left;verticalAlign=middle;whiteSpace=wrap;rounded=0;isActivity=0;autosize=0;fontColor=$fontColor;fontFamily=$fontFamily;allowArrows=0;connectable=0;shape=$shape;fontSource=https%3A%2F%2Ffonts.googleapis.com%2Fcss%3Ffamily%3D$fontFamily;"
        $value = XmlAttr("<div>$text</div>")
        $cell = '<mxCell id="{0}" value="{1}" style="{2}" vertex="1" type="{3}" editFirst="1" org="{3}{0}" parent="1"><mxGeometry x="{4}" y="{5}" width="{6}" height="{7}" as="geometry"/></mxCell>' -f $id, $value, (XmlAttr $style), $type, $x, $y, $w, $h
        $textCells.Add($cell)
        $id++
      } else {
        if ($w -gt 20 -and $h -gt 10) {
          $style = 'rSize=0;fillColor=#FFFFFF;strokeColor=#CCE5FF;align=center;spacing=0;fontSize=14;fontColor=#000000;strokeWidth=3;allowArrows=0;connectable=0;absoluteArcSize=1;arcSize=68;shape=standardShape;rounded=1;container=0;'
          $cell = '<mxCell id="{0}" value="" style="{1}" vertex="1" type="StandardShapes" editFirst="1" org="StdSh{0}" parent="1"><mxGeometry x="{2}" y="{3}" width="{4}" height="{5}" as="geometry"/></mxCell>' -f $id, (XmlAttr $style), $x, $y, $w, $h
          $shapeCells.Add($cell)
          $id++
        }
      }
    }

    foreach ($pic in [regex]::Matches($xml, '<p:pic[\s\S]*?</p:pic>')) {
      $block = $pic.Value
      $embed = Get-FirstMatch $block 'r:embed="([^"]+)"'
      $geom = Get-FirstMatch $block '<a:off x="(-?\d+)" y="(-?\d+)"/>\s*<a:ext cx="(\d+)" cy="(\d+)"/>'
      if (-not $embed -or -not $geom) { continue }

      $rid = $embed.Groups[1].Value
      if (-not $relMap.ContainsKey($rid)) { continue }
      $mediaPath = $relMap[$rid]
      $entry = $zip.GetEntry($mediaPath)
      if (-not $entry) { continue }

      $x = [math]::Round(([double]$geom.Groups[1].Value) * $scale, 2)
      $y = [math]::Round(([double]$geom.Groups[2].Value) * $scale, 2)
      $w = [math]::Round(([double]$geom.Groups[3].Value) * $scale, 2)
      $h = [math]::Round(([double]$geom.Groups[4].Value) * $scale, 2)
      if ($w -gt 950 -and $h -gt 600) { continue }

      if (-not $imageCache.ContainsKey($mediaPath)) {
        $ms = [System.IO.MemoryStream]::new()
        $stream = $entry.Open()
        $stream.CopyTo($ms)
        $stream.Close()
        $ext = [System.IO.Path]::GetExtension($mediaPath).TrimStart('.').ToLowerInvariant()
        $mime = if ($ext -eq 'jpg' -or $ext -eq 'jpeg') { 'image/jpeg' } elseif ($ext -eq 'gif') { 'image/gif' } else { 'image/png' }
        $imageCache[$mediaPath] = "data:$mime," + [Convert]::ToBase64String($ms.ToArray())
      }

      $style = 'shape=image;verticalLabelPosition=bottom;labelBackgroundColor=default;verticalAlign=top;imageAspect=0;aspect=fixed;image=' + $imageCache[$mediaPath] + ';'
      $cell = '<mxCell id="Image{0}" value="" style="{1}" vertex="1" type="Image" org="Image{0}" parent="1"><mxGeometry x="{2}" y="{3}" width="{4}" height="{5}" as="geometry"/></mxCell>' -f $id, (XmlAttr $style), $x, $y, $w, $h
      $imageCells.Add($cell)
      $id++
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
    $name = Get-PageName $slideNo
    $path = Join-Path $outDir $name
    [System.IO.File]::WriteAllText($path, $encoded, [System.Text.UTF8Encoding]::new($false))
    $created += [PSCustomObject]@{ Slide = $slideNo; File = $name; Cells = $cells.Count; KB = [math]::Round($encoded.Length / 1KB, 1) }
  }

  $created
} finally {
  $zip.Dispose()
}

