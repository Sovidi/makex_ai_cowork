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
  if ($n -ge 2 -and $n -le 3) { return ('도입{0}.txt' -f ($n - 1)) }
  if ($n -ge 4 -and $n -le 8) { return ('활동_1-{0}.txt' -f ($n - 3)) }
  if ($n -ge 9 -and $n -le 15) { return ('활동_2-{0}.txt' -f ($n - 8)) }
  if ($n -ge 16 -and $n -le 20) { return ('활동_3-{0}.txt' -f ($n - 15)) }
  if ($n -ge 21 -and $n -le 25) { return ('마무리{0}.txt' -f ($n - 20)) }
  if ($n -eq 26) { return '수고.txt' }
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

function FirstMatch([string]$text, [string]$pattern) {
  $m = [regex]::Match($text, $pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($m.Success) { return $m }
  return $null
}

function Add-TextCell($list, [ref]$id, [string]$text, [double]$x, [double]$y, [double]$w, [double]$h, [string]$type, [int]$fontSize, [string]$color, [string]$family, [string]$align) {
  $shape = if ($type -eq 'Title') { 'title' } else { 'text' }
  $style = "text;html=1;langAttribute=ko-KR;fontSize=$fontSize;strokeColor=none;fillColor=none;spacing=2;fontStyle=0;align=$align;verticalAlign=middle;whiteSpace=wrap;rounded=0;isActivity=0;autosize=0;fontColor=$color;fontFamily=$family;allowArrows=0;connectable=0;shape=$shape;fontSource=https%3A%2F%2Ffonts.googleapis.com%2Fcss%3Ffamily%3D$family;"
  $value = XmlAttr("<div>$text</div>")
  $cell = '<mxCell id="{0}" value="{1}" style="{2}" vertex="1" type="{3}" editFirst="1" org="{3}{0}" parent="1"><mxGeometry x="{4}" y="{5}" width="{6}" height="{7}" as="geometry"/></mxCell>' -f $id.Value, $value, (XmlAttr $style), $type, $x, $y, $w, $h
  $list.Add($cell)
  $id.Value++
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
  $slideCy = [double]$size.Groups[2].Value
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
        if ($r.Groups[2].Value -like '../media/*') {
          $relMap[$r.Groups[1].Value] = 'ppt/media/' + [System.IO.Path]::GetFileName($r.Groups[2].Value)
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

    foreach ($pic in [regex]::Matches($xml, '<p:pic[\s\S]*?</p:pic>')) {
      $block = $pic.Value
      $embed = FirstMatch $block 'r:embed="([^"]+)"'
      $geom = FirstMatch $block '<a:off x="(-?\d+)" y="(-?\d+)"/>\s*<a:ext cx="(\d+)" cy="(\d+)"/>'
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
      if ($w -gt 990 -and $h -gt 650) { continue }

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

    foreach ($sp in [regex]::Matches($xml, '<p:sp[\s\S]*?</p:sp>')) {
      $block = $sp.Value
      $texts = [regex]::Matches($block, '<a:t>(.*?)</a:t>', [System.Text.RegularExpressions.RegexOptions]::Singleline) |
        ForEach-Object { [System.Net.WebUtility]::HtmlDecode($_.Groups[1].Value) }
      $text = CleanText(($texts -join ''))
      if ($text.Length -eq 0) { continue }
      if ($text -match '^[\(\)\[\],\.\:／/]+$') { continue }

      $geom = FirstMatch $block '<a:off x="(-?\d+)" y="(-?\d+)"/>\s*<a:ext cx="(\d+)" cy="(\d+)"/>'
      if (-not $geom) { continue }
      $x = [math]::Round(([double]$geom.Groups[1].Value) * $scale, 2)
      $y = [math]::Round(([double]$geom.Groups[2].Value) * $scale, 2)
      $w = [math]::Round(([double]$geom.Groups[3].Value) * $scale, 2)
      $h = [math]::Round(([double]$geom.Groups[4].Value) * $scale, 2)
      if ($w -lt 15 -or $h -lt 10) { continue }

      $isHeaderTitle = ($y -lt 110 -and $w -gt 220)
      $isActivityBadge = ($y -lt 115 -and $text -match '^(활동|도입|마무리|[123]|[1-5]번 문제)$')
      $isMainQuestion = ($y -ge 105 -and $y -lt 230 -and $w -gt 450)
      $isPrompt = ($text -match '[\?？]|봅시다|확인하기|찾기|정리하기|표현하기|추리하기|관찰하기')
      $isAnswer = ($text -match '(습니다|입니다|이에요|해요|운반|쌓이게|퇴적물|검색|Ｏ|Ｘ|O|X)' -and $y -gt 200)
      $keep = $isHeaderTitle -or $isActivityBadge -or $isMainQuestion -or $isPrompt -or $isAnswer -or $slideNo -eq 1
      if (-not $keep) { continue }

      $type = if ($isHeaderTitle -or $isActivityBadge) { 'Title' } else { 'Text' }
      $fontSize = if ($isActivityBadge) { 32 } elseif ($isHeaderTitle) { 33 } elseif ($isMainQuestion -or ($isPrompt -and $w -gt 500)) { 36 } elseif ($text.Length -le 4) { 34 } else { 32 }
      $family = if ($isActivityBadge) { 'TmoneyRoundWindExtraBold' } elseif ($isHeaderTitle -or $isMainQuestion) { 'SUIT-SemiBold' } else { 'SUIT-Medium' }
      $color = if ($isAnswer) { '#0066CC' } elseif ($isActivityBadge -and $text -match '^[123]$') { '#FFFF33' } elseif ($isActivityBadge) { '#FFFFFF' } else { '#000000' }
      $align = if ($text.Length -le 3) { 'center' } else { 'left' }
      Add-TextCell $textCells ([ref]$id) $text $x $y $w $h $type $fontSize $color $family $align
    }

    # Keep answer and quiz pages paste-friendly with simple reveal controls.
    $needsReveal = ($slideNo -in @(5,7,19,20,21,22,23,24,25))
    if ($needsReveal) {
      $style = 'rSize=0;fillColor=#FFFFFF;strokeColor=#CCE5FF;align=center;spacing=0;fontSize=14;fontColor=#000000;strokeWidth=4;allowArrows=0;connectable=0;absoluteArcSize=1;arcSize=68;shape=standardShape;rounded=1;container=0;'
      $shapeCells.Add(('<mxCell id="{0}" value="" style="{1}" vertex="1" type="StandardShapes" editFirst="1" org="StdSh{0}" parent="1"><mxGeometry x="80" y="310" width="840" height="155" as="geometry"/></mxCell>' -f $id, (XmlAttr $style))); $id++
      $buttonStyle = 'shape=clickStateButton2;whiteSpace=wrap;html=1;align=center;allowArrows=0;recursiveResize=0;collapsible=0;rounded=1;arcSize=10;imageResize=true;imageWidth=44;imageHeight=45;imageAlign=center;strokeColor=none;imageVerticalAlign=middle;fillColor=#FFFFFF;answer=1;'
      $shapeCells.Add(('<mxCell id="{0}" value="" style="{1}" vertex="1" type="DoubleStateButton" originType="ClickStateButton2" editFirst="1" org="CkImg1" parent="1"><mxGeometry x="80" y="310" width="840" height="155" as="geometry"/></mxCell>' -f $id, (XmlAttr $buttonStyle))); $id++
      $script = 'EVENTSTART Name:ShowAnswers SCRIPTSTART var CkImg1 = presenter.playerController.getModule(&quot;CkImg1&quot;); CkImg1.select(); SCRIPTEND EVENTEND EVENTSTART Name:HideAnswers SCRIPTSTART var CkImg1 = presenter.playerController.getModule(&quot;CkImg1&quot;); CkImg1.deselect(); SCRIPTEND EVENTEND '
      $shapeCells.Add(('<mxCell id="{0}" type="AdvancedConnector" script="{1}" parent="1" org="AdCon1"/>' -f $id, (XmlAttr $script))); $id++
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
    [System.IO.File]::WriteAllText((Join-Path $outDir $name), $encoded, [System.Text.UTF8Encoding]::new($false))
    $created += [PSCustomObject]@{ Slide = $slideNo; File = $name; Cells = $cells.Count; KB = [math]::Round($encoded.Length / 1KB, 1) }
  }

  $created
} finally {
  $zip.Dispose()
}

