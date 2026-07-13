param(
  [Parameter(Mandatory = $true)]
  [string]$PptPath,

  [Parameter(Mandatory = $true)]
  [string]$OutRoot,

  [string]$TemplateRoot = '.\저작물\5-1_매체+과학\5-1_매체+과학_7~8차시_PPT'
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
  if ($n -eq 1) { return '학습주제.txt' }
  if ($n -ge 2 -and $n -le 3) { return ('도입{0}.txt' -f ($n - 1)) }
  if ($n -ge 4 -and $n -le 8) { return ('활동_1-{0}.txt' -f ($n - 3)) }
  if ($n -ge 9 -and $n -le 12) { return ('활동_2-{0}.txt' -f ($n - 8)) }
  if ($n -ge 13 -and $n -le 16) { return ('활동_3-{0}.txt' -f ($n - 12)) }
  if ($n -eq 17) { return '마무리1.txt' }
  if ($n -eq 18) { return '수고.txt' }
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
  $relsXml = $sr.ReadToEnd()
  $sr.Close()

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

function Get-FontSize([string]$block, [double]$y, [string]$text, [bool]$isAnswer) {
  if ($y -lt 115) { return 33 }
  if ($y -ge 115 -and $y -lt 230) { return 36 }
  if ($text.Length -le 3) { return 34 }
  if ($isAnswer) { return 34 }
  return 34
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

  $ms = [System.IO.MemoryStream]::new()
  $stream = $entry.Open()
  $stream.CopyTo($ms)
  $stream.Close()

  $ext = [System.IO.Path]::GetExtension($mediaPath).TrimStart('.').ToLowerInvariant()
  $mime = if ($ext -eq 'jpg' -or $ext -eq 'jpeg') { 'image/jpeg' } elseif ($ext -eq 'gif') { 'image/gif' } else { 'image/png' }
  $imageCache[$mediaPath] = "data:$mime," + [Convert]::ToBase64String($ms.ToArray())
  return $imageCache[$mediaPath]
}

function Read-DecodedMx([string]$path) {
  return [System.Web.HttpUtility]::UrlDecode((Get-Content -Raw -LiteralPath $path))
}

function Get-ImageStyleByGeometry([string]$xml, [double]$x, [double]$y, [double]$w, [double]$h) {
  foreach ($cell in [regex]::Matches($xml, '<mxCell\b[^>]*type="Image"[\s\S]*?</mxCell>', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
    $s = $cell.Value
    $g = [regex]::Match($s, '<mxGeometry[^>]*x="([^"]+)"[^>]*y="([^"]+)"[^>]*width="([^"]+)"[^>]*height="([^"]+)"')
    if (-not $g.Success) { continue }
    $cx = [double]$g.Groups[1].Value; $cy = [double]$g.Groups[2].Value; $cw = [double]$g.Groups[3].Value; $ch = [double]$g.Groups[4].Value
    if ([math]::Abs($cx - $x) -lt 2 -and [math]::Abs($cy - $y) -lt 2 -and [math]::Abs($cw - $w) -lt 2 -and [math]::Abs($ch - $h) -lt 2) {
      return [regex]::Match($s, 'style="([^"]+)"').Groups[1].Value
    }
  }
  return $null
}

function Get-FirstStyleByType([string]$xml, [string]$type) {
  $m = [regex]::Match($xml, ('<mxCell\b[^>]*type="' + [regex]::Escape($type) + '"[\s\S]*?</mxCell>'), [System.Text.RegularExpressions.RegexOptions]::Singleline)
  if ($m.Success) { return [regex]::Match($m.Value, 'style="([^"]+)"').Groups[1].Value }
  return $null
}

function Add-TemplateImage($list, [ref]$id, [string]$style, [double]$x, [double]$y, [double]$w, [double]$h) {
  if (-not $style) { return }
  $cell = '<mxCell id="Image{0}" value="" style="{1}" vertex="1" type="Image" org="Image{0}" parent="1"><mxGeometry x="{2}" y="{3}" width="{4}" height="{5}" as="geometry"/></mxCell>' -f $id.Value, (XmlAttr $style), $x, $y, $w, $h
  $list.Add($cell)
  $id.Value++
}

function Add-ImageCell($list, [ref]$id, [string]$dataUri, [double]$x, [double]$y, [double]$w, [double]$h) {
  if (-not $dataUri) { return }
  if ($w -le 0 -or $h -le 0) { return }
  $style = 'shape=image;verticalLabelPosition=bottom;labelBackgroundColor=default;verticalAlign=top;imageAspect=0;aspect=fixed;image=' + $dataUri + ';'
  $cell = '<mxCell id="Image{0}" value="" style="{1}" vertex="1" type="Image" org="Image{0}" parent="1"><mxGeometry x="{2}" y="{3}" width="{4}" height="{5}" as="geometry"/></mxCell>' -f $id.Value, (XmlAttr $style), $x, $y, $w, $h
  $list.Add($cell)
  $id.Value++
}

function Add-ShapeCell($list, [ref]$id, [double]$x, [double]$y, [double]$w, [double]$h, [string]$fill, [string]$stroke, [bool]$rounded) {
  if ($w -le 0 -or $h -le 0) { return }
  if (-not $fill) { $fill = 'none' }
  if (-not $stroke) { $stroke = 'none' }
  $roundedFlag = if ($rounded) { '1' } else { '0' }
  $strokeWidth = if ($stroke -eq 'none') { 1 } else { 2 }
  $style = "rSize=0;fillColor=$fill;strokeColor=$stroke;align=center;spacing=0;fontSize=14;fontColor=#000000;strokeWidth=$strokeWidth;allowArrows=0;connectable=0;absoluteArcSize=1;arcSize=68;shape=standardShape;rounded=$roundedFlag;container=0;"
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

function Add-DoubleStateButton($list, [ref]$id, [string]$style, [string]$org, [double]$x, [double]$y, [double]$w, [double]$h) {
  if (-not $style) {
    $style = 'shape=clickStateButton2;whiteSpace=wrap;html=1;align=center;allowArrows=0;recursiveResize=0;collapsible=0;rounded=1;arcSize=10;imageResize=true;imageWidth=44;imageHeight=45;imageAlign=center;strokeColor=none;imageVerticalAlign=middle;fillColor=#FFFFFF;answer=1;'
  }
  $cell = '<mxCell id="{0}" value="" style="{1}" vertex="1" type="DoubleStateButton" originType="ClickStateButton2" editFirst="1" org="{2}" parent="1"><mxGeometry x="{3}" y="{4}" width="{5}" height="{6}" as="geometry"/></mxCell>' -f $id.Value, (XmlAttr $style), $org, $x, $y, $w, $h
  $list.Add($cell)
  $id.Value++
}

function Build-AdvancedConnectorScript([string[]]$names) {
  $show = 'EVENTSTART Name:PageLoaded SCRIPTSTART  SCRIPTEND EVENTEND  EVENTSTART Name:ShowAnswers SCRIPTSTART '
  $hide = ' SCRIPTEND EVENTEND  EVENTSTART Name:HideAnswers SCRIPTSTART '
  $events = ''
  foreach ($name in $names) {
    $show += "var $name = presenter.playerController.getModule(&quot;$name&quot;); $name.select(); $name.getView().style.setProperty(&quot;background&quot; , &quot;&quot;); "
    $hide += "var $name = presenter.playerController.getModule(&quot;$name&quot;); $name.deselect(); $name.getView().style.setProperty(&quot;background&quot; , &quot;rgb(255, 255, 255)&quot;); "
    $events += " SCRIPTEND EVENTEND  EVENTSTART Source:$name SCRIPTSTART var $name = presenter.playerController.getModule(&quot;$name&quot;); if($name.isSelected()){ $name.getView().style.setProperty(&quot;background&quot; , &quot;&quot;); }else{ $name.getView().style.setProperty(&quot;background&quot; , &quot;rgb(255, 255, 255)&quot;); }"
  }
  return $show + $hide + $events + ' SCRIPTEND EVENTEND  '
}

function Add-AdvancedConnector($list, [ref]$id, [string[]]$names) {
  if ($names.Count -eq 0) { return }
  $script = Build-AdvancedConnectorScript $names
  $cell = '<mxCell id="{0}" type="AdvancedConnector" script="{1}" parent="1" org="AdCon1"/>' -f $id.Value, (XmlAttr $script)
  $list.Add($cell)
  $id.Value++
}

function Is-AnswerColor([string]$color) {
  return $color -in @('#0033CC', '#003399', '#0066CC', '#0070C0', '#00B050', '#C00000')
}

function Is-AnswerText([string]$plain, [double]$y, [string]$color) {
  if (Is-AnswerColor $color) { return $true }
  if ($y -lt 260) { return $false }
  if ($plain -match '[\?？]') { return $false }
  if ($plain -match '[\(（]\s*[　 ]*\s*[\)）]') { return $false }
  if ($plain -in @('종류', '관찰한 화석의 모습과 특징', '검색어１', '검색어 2', '적합성', '신뢰성', '최신성', '화석 모형 만드는 과정', '화석이 만들어지는 과정', '비슷한 점', '다른 점', '조개 화석 모형', '조개 화석', '조개 화석 카드의 조개 화석 모습', '점토에 남은 조개껍데기 자국', '<보기>', '신뢰 목적 최신')) { return $false }
  if ($plain -in @('목적', '최신', '신뢰', '지층', '단단', '모습', '생물', '퇴적물', '삼엽충')) { return $true }
  if ($plain -match '(입니다|습니다|됩니다|합니다|있다\.|있습니다\.|때문입니다|것입니다|수 있다|수 있습니다|남는다|남아 있다|걸린다|떨어집니다|부족합니다)') { return $true }
  return $false
}

function Get-ActivityInfo([int]$slideNo) {
  if ($slideNo -ge 4 -and $slideNo -le 8) { return [PSCustomObject]@{ Num = '1'; Title = '화석을 소개하는 자료 만들기 계획 세우기' } }
  if ($slideNo -ge 9 -and $slideNo -le 12) { return [PSCustomObject]@{ Num = '2'; Title = '검색 도구를 이용하여 화석에 대해 소개할 내용 조사하기' } }
  if ($slideNo -ge 13 -and $slideNo -le 16) { return [PSCustomObject]@{ Num = '3'; Title = '화석을 소개하는 자료 만들기' } }
  return $null
}

function Convert-BodyGeometry($geom) {
  $x = [double]$geom.X
  $y = [double]$geom.Y
  $w = [double]$geom.W
  $h = [double]$geom.H

  if ($y -ge 115) {
    if ($x -ge 120) {
      $x -= 83
    } elseif ($x -ge 80) {
      $x -= 60
    }
    $y -= 65
  }

  if ($x -lt 20) { $x = 20 }
  if ($y -lt 115) { $y = 115 }
  if (($x + $w) -gt 980) { $w = 980 - $x }
  if ($w -lt 20) { $w = 20 }

  return [PSCustomObject]@{
    X = [math]::Round($x, 2)
    Y = [math]::Round($y, 2)
    W = [math]::Round($w, 2)
    H = [math]::Round($h, 2)
  }
}

function Add-ActivityHeader($cells, [ref]$id, $templates, [string]$num, [string]$title) {
  Add-TemplateImage $cells $id $templates.ActivityHeader 20 30 960 79.83
  Add-TextCell $cells $id '활동' 33.99 32 56.77 40 'Title' 20 '#FFFFFF' 'TmoneyRoundWindExtraBold' 'center'
  Add-TextCell $cells $id $num 42.45 50.01 40 60 'Title' 32 '#FFFF33' 'TmoneyRoundWindExtraBold' 'center'
  Add-TextCell $cells $id $title 130 39 760 65 'Title' 33 '#000000' 'SUIT-SemiBold' 'left'
}

function Add-IntroHeader($cells, [ref]$id, $templates, [string]$title) {
  Add-TemplateImage $cells $id $templates.IntroHeader 175 30 804 80
  Add-TemplateImage $cells $id $templates.IntroBadge 20 30 80 80
  Add-TextCell $cells $id '도입' 100 50 75 40 'Title' 28 '#6398D1' 'TmoneyRoundWindExtraBold' 'center'
  Add-TemplateImage $cells $id $templates.IntroIcon 215 45 40 50
  Add-TextCell $cells $id $title 265 34 560 75 'Title' 30 '#000000' 'SUIT-SemiBold' 'left'
}

function Add-SummaryHeader($cells, [ref]$id, $templates) {
  Add-TemplateImage $cells $id $templates.SummaryHeader 210 30 771 80
  Add-TemplateImage $cells $id $templates.SummaryBadge 20 30.4 80 80
  Add-TextCell $cells $id '마무리' 100 50 110 40 'Title' 28 '#6398D1' 'TmoneyRoundWindExtraBold' 'center'
  Add-TemplateImage $cells $id $templates.SummaryIcon 260 46 40 50
  Add-TextCell $cells $id '학습 내용 정리하기' 310 34 270 75 'Title' 30 '#000000' 'SUIT-SemiBold' 'left'
}

$templateRootPath = Resolve-Path -LiteralPath $TemplateRoot
$activityTemplateXml = Read-DecodedMx (Join-Path $templateRootPath.Path '활동_1-2.txt')
$introTemplateXml = Read-DecodedMx (Join-Path $templateRootPath.Path '도입1.txt')
$summaryTemplateXml = Read-DecodedMx (Join-Path $templateRootPath.Path '마무리1.txt')
$subjectTemplateXml = Read-DecodedMx (Join-Path $templateRootPath.Path '학습주제.txt')
$thanksTemplateEncoded = Get-Content -Raw -LiteralPath (Join-Path $templateRootPath.Path '수고.txt')

$templates = [PSCustomObject]@{
  ActivityHeader = Get-ImageStyleByGeometry $activityTemplateXml 20 30 960 79.83
  ActivityMainIcon = Get-ImageStyleByGeometry $activityTemplateXml 40 125 30 40
  ActivitySubIcon = Get-ImageStyleByGeometry $activityTemplateXml 40 177.5 30 40
  IntroHeader = Get-ImageStyleByGeometry $introTemplateXml 175 30 804 80
  IntroBadge = Get-ImageStyleByGeometry $introTemplateXml 20 30 80 80
  IntroIcon = Get-ImageStyleByGeometry $introTemplateXml 215 45 40 50
  SummaryHeader = Get-ImageStyleByGeometry $summaryTemplateXml 210 30 771 80
  SummaryBadge = Get-ImageStyleByGeometry $summaryTemplateXml 20 30.4 80 80
  SummaryIcon = Get-ImageStyleByGeometry $summaryTemplateXml 260 46 40 50
  SummaryQuestionIcon = Get-ImageStyleByGeometry $summaryTemplateXml 40 125 30 40
  SubjectCard = Get-ImageStyleByGeometry $subjectTemplateXml 40 170 322.42 380
  SubjectDivider = Get-ImageStyleByGeometry $subjectTemplateXml 130 269 1 140
  SubjectLine1 = Get-ImageStyleByGeometry $subjectTemplateXml 370 222.5 590 9.22
  SubjectLine2 = Get-ImageStyleByGeometry $subjectTemplateXml 370 550 590 9.22
  SubjectAct1Icon = Get-ImageStyleByGeometry $subjectTemplateXml 370.06 248.5 60 40
  SubjectSummaryIcon = Get-ImageStyleByGeometry $subjectTemplateXml 370.06 570 80 40
  SubjectIntroIcon = Get-ImageStyleByGeometry $subjectTemplateXml 370 170 60 40
  SubjectHeader = Get-ImageStyleByGeometry $subjectTemplateXml 115 34.93 875 110
  SubjectHeaderIcon = Get-ImageStyleByGeometry $subjectTemplateXml 160 40 40 50
  SubjectBadge = Get-ImageStyleByGeometry $subjectTemplateXml 30 40 80 80
  DsbStyle = Get-FirstStyleByType $activityTemplateXml 'DoubleStateButton'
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

    if ($slideNo -eq 18) {
      [System.IO.File]::WriteAllText((Join-Path $outDir (Get-PageName $slideNo)), $thanksTemplateEncoded, [System.Text.UTF8Encoding]::new($false))
      $created += [PSCustomObject]@{ Slide = $slideNo; File = (Get-PageName $slideNo); Cells = 9; KB = [math]::Round($thanksTemplateEncoded.Length / 1KB, 1) }
      continue
    }

    if ($slideNo -eq 1) {
      $subjectCells = [System.Collections.Generic.List[string]]::new()
      $subjectCells.Add('<mxCell id="0"/>')
      $subjectCells.Add('<mxCell id="1" parent="0"/>')
      $sid = 2
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectCard 40 170 322.42 380
      Add-TextCell $subjectCells ([ref]$sid) '학습 주제' 150 230 110 30 'Text' 22 '#5C97D1' 'SUIT-SemiBold' 'center'
      Add-TextCell $subjectCells ([ref]$sid) '매체를 활용하여<br>화석을 소개하는<br>자료 만들기' 85 250 240 160 'Text' 28 '#000000' 'SUIT-SemiBold' 'center'
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectDivider 130 269 1 140
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectLine1 370 222.5 590 9.22
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectLine2 370 550 590 9.22
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectIntroIcon 370 170 60 40
      Add-TextCell $subjectCells ([ref]$sid) '화석 연구자의 인터뷰 영상 보기' 460 160 430 60 'Text' 25 '#000000' 'SUIT-SemiBold' 'left'
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectAct1Icon 370.06 248.5 60 40
      Add-TextCell $subjectCells ([ref]$sid) '활동 1' 460 245 85 50 'Text' 25 '#5C97D1' 'SUIT-SemiBold' 'center'
      Add-TextCell $subjectCells ([ref]$sid) '화석을 소개하는 자료 만들기<br>계획 세우기' 560 240 400 100 'Text' 25 '#000000' 'SUIT-SemiBold' 'left'
      Add-TextCell $subjectCells ([ref]$sid) '활동 2' 460.06 340 90 50 'Text' 25 '#5C97D1' 'SUIT-SemiBold' 'center'
      Add-TextCell $subjectCells ([ref]$sid) '검색 도구를 이용하여 화석에 대해<br>소개할 내용 조사하기' 560 340 400 100 'Text' 25 '#000000' 'SUIT-SemiBold' 'left'
      Add-TextCell $subjectCells ([ref]$sid) '활동 3' 460 440 90 50 'Text' 25 '#5C97D1' 'SUIT-SemiBold' 'center'
      Add-TextCell $subjectCells ([ref]$sid) '매체를 활용하여 화석을 소개하는<br>자료 만들기' 560 440 400 100 'Text' 25 '#000000' 'SUIT-SemiBold' 'left'
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectSummaryIcon 370.06 570 80 40
      Add-TextCell $subjectCells ([ref]$sid) '학습 내용 정리하기' 460.06 565 280 50 'Text' 25 '#000000' 'SUIT-SemiBold' 'left'
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectHeader 115 34.93 875 110
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectHeaderIcon 160 40 40 50
      Add-TextCell $subjectCells ([ref]$sid) '매체를 활용하여 화석을 소개하는 자료 만들기' 212.5 35 737.5 110 'Title' 31 '#000000' 'SUIT-SemiBold' 'left'
      Add-TemplateImage $subjectCells ([ref]$sid) $templates.SubjectBadge 30 40 80 80
      $subjectCells.Add(('<mxCell id="{0}" type="ShowAnswer" org="ShAns1" parent="1"/>' -f $sid)); $sid++
      $subjectCells.Add(('<mxCell id="{0}" type="ResetButton" org="RsBtn1" parent="1"/>' -f $sid)); $sid++
      $subjectCells.Add(('<mxCell id="{0}" type="CompletionProgress" org="Prgss1" parent="1"/>' -f $sid)); $sid++
      $subjectXml = '<mxGraphModel><root>' + ($subjectCells -join '') + '</root></mxGraphModel>'
      $encodedSubject = [System.Web.HttpUtility]::UrlEncode($subjectXml).Replace('+', '%20')
      [System.IO.File]::WriteAllText((Join-Path $outDir (Get-PageName $slideNo)), $encodedSubject, [System.Text.UTF8Encoding]::new($false))
      $created += [PSCustomObject]@{ Slide = $slideNo; File = (Get-PageName $slideNo); Cells = ([regex]::Matches($subjectXml, '<mxCell\b').Count); KB = [math]::Round($encodedSubject.Length / 1KB, 1) }
      continue
    }

    $sr = [System.IO.StreamReader]::new($slideEntry.Open())
    $xml = $sr.ReadToEnd()
    $sr.Close()

    $relMap = Get-RelMap $zip "ppt/slides/_rels/slide$slideNo.xml.rels"

    $cells = [System.Collections.Generic.List[string]]::new()
    $cells.Add('<mxCell id="0"/>')
    $cells.Add('<mxCell id="1" parent="0"/>')
    $id = 2
    $answerNames = [System.Collections.Generic.List[string]]::new()

    $allText = [System.Collections.Generic.List[object]]::new()
    foreach ($sp in [regex]::Matches($xml, '<p:sp\b[\s\S]*?</p:sp>', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
      $block = $sp.Value
      $spPr = Get-ShapePart $block
      $geom = Get-Geometry $spPr $scale
      if (-not $geom) { continue }
      $payload = Get-TextPayload $block
      if ($payload.Plain.Length -eq 0) { continue }
      $color = Get-RunColor $block
      $allText.Add([PSCustomObject]@{ Block = $block; Geom = $geom; Plain = $payload.Plain; Html = $payload.Html; Color = $color })
    }

    $activity = Get-ActivityInfo $slideNo
    if ($slideNo -ge 2 -and $slideNo -le 3) {
      Add-IntroHeader $cells ([ref]$id) $templates '희귀한 화석에 대한 영상 보기'
    } elseif ($activity) {
      Add-ActivityHeader $cells ([ref]$id) $templates $activity.Num $activity.Title
    } elseif ($slideNo -eq 17) {
      Add-SummaryHeader $cells ([ref]$id) $templates
    }

    $titleRows = $allText | Where-Object { $_.Geom.Y -lt 115 }
    $mainCandidates = $allText | Where-Object { $_.Geom.Y -ge 140 -and $_.Geom.Y -lt 225 -and $_.Geom.W -gt 500 }
    $subCandidates = $allText | Where-Object { $_.Geom.Y -ge 225 -and $_.Geom.Y -lt 270 -and $_.Geom.W -gt 500 }

    if ($slideNo -ge 2 -and $slideNo -le 3) {
      $main = $mainCandidates | Select-Object -First 1
      if ($main) {
        Add-TemplateImage $cells ([ref]$id) $templates.ActivityMainIcon 40 125 30 40
        Add-TextCell $cells ([ref]$id) $main.Html 80 115 880 60 'Text' 36 '#000000' 'SUIT-SemiBold' 'left'
      }
    } elseif ($activity) {
      $main = $mainCandidates | Select-Object -First 1
      $sub = $subCandidates | Select-Object -First 1
      if ($main) {
        Add-TemplateImage $cells ([ref]$id) $templates.ActivityMainIcon 40 125 30 40
        Add-TextCell $cells ([ref]$id) $main.Html 80 115 880 60 'Text' 36 '#000000' 'SUIT-SemiBold' 'left'
      }
      if ($sub) {
        Add-TemplateImage $cells ([ref]$id) $templates.ActivitySubIcon 40 177.5 30 40
        Add-TextCell $cells ([ref]$id) $sub.Html 80 175 880 60 'Text' 33 '#000000' 'SUIT-Medium' 'left'
      }
    } elseif ($slideNo -eq 17) {
      $main = $mainCandidates | Select-Object -First 1
      if ($main) {
        Add-TemplateImage $cells ([ref]$id) $templates.SummaryQuestionIcon 40 125 30 40
        Add-TextCell $cells ([ref]$id) $main.Html 80 115 880 60 'Text' 36 '#000000' 'SUIT-SemiBold' 'left'
      }
    }

    foreach ($pic in [regex]::Matches($xml, '<p:pic\b[\s\S]*?</p:pic>', [System.Text.RegularExpressions.RegexOptions]::Singleline)) {
      $block = $pic.Value
      $embed = [regex]::Match($block, 'r:embed="([^"]+)"')
      $geom = Get-Geometry $block $scale
      if (-not $embed.Success -or -not $geom) { continue }
      if ($geom.W -lt 55 -and $geom.H -lt 55) { continue }
      if ($geom.X -lt 260 -and $geom.Y -lt 170) { continue }
      if ($geom.X -lt 160 -and $geom.Y -lt 260 -and $geom.W -lt 80) { continue }

      $rid = $embed.Groups[1].Value
      if (-not $relMap.ContainsKey($rid)) { continue }
      $mediaPath = Resolve-Target $relMap[$rid].Target
      $dataUri = Get-ImageData $zip $imageCache $mediaPath
      $ng = Convert-BodyGeometry $geom
      Add-ImageCell $cells ([ref]$id) $dataUri $ng.X $ng.Y $ng.W $ng.H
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
      $hasVisibleShape = ($fill -or $stroke) -and -not ($payload.Plain.Length -gt 0 -and $hasNoFill)
      if ($hasVisibleShape -and $geom.Y -gt 200) {
        $ng = Convert-BodyGeometry $geom
        Add-ShapeCell $cells ([ref]$id) $ng.X $ng.Y $ng.W $ng.H $fill $stroke ($prst -eq 'roundRect')
      }
    }

    foreach ($t in $allText) {
      $originalG = $t.Geom
      $g = Convert-BodyGeometry $originalG
      $plain = $t.Plain
      if ($plain -match '^[\(\)\[\],\.\:／/]+$') { continue }
      if ($originalG.Y -lt 115) { continue }
      if ($originalG.Y -ge 140 -and $originalG.Y -lt 225 -and $originalG.W -gt 500) { continue }
      if ($activity -and $originalG.Y -ge 225 -and $originalG.Y -lt 255 -and $originalG.W -gt 500) { continue }

      $isAnswer = Is-AnswerText $plain $g.Y $t.Color
      $color = if ($isAnswer) { '#0066CC' } else { $t.Color }
      if ($plain.Length -le 3 -and $plain -match '^[가-힣0-9]+$' -and -not $isAnswer) { $color = '#000000' }
      $family = if ($isAnswer) { 'SUIT-Medium' } else { 'SUIT-Medium' }
      $fontSize = Get-FontSize $t.Block $g.Y $plain $isAnswer
      $align = if ($t.Block -match 'algn="ctr"' -or ($plain.Length -le 6 -and $g.W -lt 400)) { 'center' } else { 'left' }
      Add-TextCell $cells ([ref]$id) $t.Html $g.X $g.Y $g.W $g.H 'Text' $fontSize $color $family $align

      if ($isAnswer -and $g.Y -gt 260) {
        $name = 'CkImg' + (3 + $answerNames.Count)
        $answerNames.Add($name)
        $bx = [math]::Max(0, $g.X - 5)
        $by = [math]::Max(0, $g.Y - 4)
        $bw = [math]::Max(70, [math]::Min(900, $g.W + 10))
        $bh = [math]::Max(42, $g.H + 8)
        Add-DoubleStateButton $cells ([ref]$id) $templates.DsbStyle $name $bx $by $bw $bh
      }
    }

    Add-AdvancedConnector $cells ([ref]$id) $answerNames.ToArray()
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



