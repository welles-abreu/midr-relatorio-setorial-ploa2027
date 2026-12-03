param(
    [string]$InputTsv = "C:\Users\Adm\.gemini\antigravity\scratch\midr-relatorio-setorial-2027\midr_dados.tsv",
    [string]$OutputXlsx = "C:\Users\Adm\.gemini\antigravity\scratch\midr-relatorio-setorial-2027\midr_relatorio_setorial_ploa2027_consolidado.xlsx"
)

$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Security

function Escape-Xml([string]$s) {
    if ($null -eq $s) { return "" }
    return [System.Security.SecurityElement]::Escape($s)
}

function Get-ColLetter([int]$colIndex) {
    $letter = ""
    while ($colIndex -gt 0) {
        $mod = ($colIndex - 1) % 26
        $letter = [char](65 + $mod) + $letter
        $colIndex = [math]::Floor(($colIndex - $mod) / 26)
    }
    return $letter
}

$rows = Import-Csv -Path $InputTsv -Delimiter "`t" -Encoding UTF8
$totalRows = $rows.Count
$lastRow = $totalRows + 1

$headers = @(
    "Código UO",
    "Unidade Orçamentária",
    "Código Programa",
    "Programa",
    "Funcional/Programática",
    "Sequencial",
    "Descrição da Ação + Subtítulo",
    "ESF",
    "GND",
    "RP",
    "MA",
    "IDU",
    "FTE",
    "Proposta (A)",
    "Ajustes Parpré (B)",
    "Acréscimos (C)",
    "Cancelamentos (D)",
    "Rel. Setorial (E)"
)

# Build worksheet XML
$sb = New-Object System.Text.StringBuilder
$null = $sb.Append('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
$null = $sb.Append('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">')
$null = $sb.Append('<sheetViews><sheetView tabSelected="1" workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>')
$null = $sb.Append('<sheetFormatPr defaultRowHeight="18"/>')
$null = $sb.Append('<cols>')
$colWidths = @(11, 52, 16, 46, 24, 13, 68, 6, 6, 6, 6, 6, 8, 18, 18, 18, 18, 18)
for ($i = 0; $i -lt $colWidths.Count; $i++) {
    $c = $i + 1
    $w = $colWidths[$i]
    $null = $sb.Append("<col min=`"$c`" max=`"$c`" width=`"$w`" customWidth=`"1`"/>")
}
$null = $sb.Append('</cols>')
$null = $sb.Append('<sheetData>')

# Header row (style 1)
$null = $sb.Append('<row r="1" ht="24" customHeight="1">')
for ($c = 1; $c -le $headers.Count; $c++) {
    $ref = (Get-ColLetter $c) + "1"
    $val = Escape-Xml $headers[$c - 1]
    $null = $sb.Append("<c r=`"$ref`" t=`"inlineStr`" s=`"1`"><is><t>$val</t></is></c>")
}
$null = $sb.Append('</row>')

# Data rows
# Styles:
# 0 = default
# 1 = header (navy fill, white bold text, centered)
# 2 = text left
# 3 = text centered
# 4 = integer centered
# 5 = currency/number #,##0;-#,##0;0
$rIdx = 2
foreach ($r in $rows) {
    $null = $sb.Append("<row r=`"$rIdx`">")

    $textLeftCols = @(
        @{ Col = 1; Val = $r.UO_Codigo; Style = 3 },
        @{ Col = 2; Val = $r.UO_Nome; Style = 2 },
        @{ Col = 3; Val = $r.Prog_Codigo; Style = 3 },
        @{ Col = 4; Val = $r.Prog_Nome; Style = 2 },
        @{ Col = 5; Val = $r.Funcional_Programatica; Style = 3 },
        @{ Col = 6; Val = $r.Sequencial; Style = 3 },
        @{ Col = 7; Val = $r.Descricao_Acao_Subtitulo; Style = 2 },
        @{ Col = 8; Val = $r.ESF; Style = 3 }
    )

    foreach ($item in $textLeftCols) {
        $ref = (Get-ColLetter $item.Col) + $rIdx
        $val = Escape-Xml $item.Val
        $s = $item.Style
        $null = $sb.Append("<c r=`"$ref`" t=`"inlineStr`" s=`"$s`"><is><t>$val</t></is></c>")
    }

    $intCols = @(
        @{ Col = 9; Val = $r.GND },
        @{ Col = 10; Val = $r.RP },
        @{ Col = 11; Val = $r.MA },
        @{ Col = 12; Val = $r.IDU },
        @{ Col = 13; Val = $r.FTE }
    )
    foreach ($item in $intCols) {
        $ref = (Get-ColLetter $item.Col) + $rIdx
        $val = [int]$item.Val
        $null = $sb.Append("<c r=`"$ref`" s=`"4`"><v>$val</v></c>")
    }

    $numCols = @(
        @{ Col = 14; Val = $r.Proposta },
        @{ Col = 15; Val = $r.Ajustes_Parpre },
        @{ Col = 16; Val = $r.Acrescimos },
        @{ Col = 17; Val = $r.Cancelamentos }
    )
    foreach ($item in $numCols) {
        $ref = (Get-ColLetter $item.Col) + $rIdx
        $val = [long]$item.Val
        $null = $sb.Append("<c r=`"$ref`" s=`"5`"><v>$val</v></c>")
    }

    # Col 18: Rel. Setorial formula + cached value
    $ref18 = "R$rIdx"
    $val18 = [long]$r.Rel_Setorial
    $null = $sb.Append("<c r=`"$ref18`" s=`"5`"><f>N$rIdx+O$rIdx+P$rIdx+Q$rIdx</f><v>$val18</v></c>")

    $null = $sb.Append('</row>')
    $rIdx++
}

$null = $sb.Append('</sheetData>')
$null = $sb.Append("<autoFilter ref=`"A1:R$lastRow`"/>")
$null = $sb.Append('</worksheet>')
$sheetXml = $sb.ToString()

$contentTypesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>
'@

$relsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>
'@

$workbookRelsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>
'@

$workbookXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="MIDR_Consolidado" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>
'@

$stylesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="#,##0;-#,##0;0"/>
  </numFmts>
  <fonts count="2">
    <font><sz val="10"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
  </fonts>
  <fills count="3">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF1F4E78"/></patternFill></fill>
  </fills>
  <borders count="2">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="thin"><color rgb="FFD9D9D9"/></left>
      <right style="thin"><color rgb="FFD9D9D9"/></right>
      <top style="thin"><color rgb="FFD9D9D9"/></top>
      <bottom style="thin"><color rgb="FFD9D9D9"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellStyleXfs count="1">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
  </cellStyleXfs>
  <cellXfs count="6">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="1" xfId="0" applyNumberFormat="1" applyBorder="1" applyAlignment="1"><alignment horizontal="right" vertical="center"/></xf>
  </cellXfs>
</styleSheet>
'@

if (Test-Path $OutputXlsx) { Remove-Item $OutputXlsx -Force }

$zipStream = [System.IO.File]::Open($OutputXlsx, [System.IO.FileMode]::Create)
$archive = New-Object System.IO.Compression.ZipArchive($zipStream, [System.IO.Compression.ZipArchiveMode]::Create)

function Add-ZipEntry($arch, [string]$entryName, [string]$content) {
    $entry = $arch.CreateEntry($entryName)
    $writer = New-Object System.IO.StreamWriter($entry.Open(), [System.Text.UTF8Encoding]::new($false))
    $writer.Write($content)
    $writer.Dispose()
}

Add-ZipEntry $archive "[Content_Types].xml" $contentTypesXml
Add-ZipEntry $archive "_rels/.rels" $relsXml
Add-ZipEntry $archive "xl/workbook.xml" $workbookXml
Add-ZipEntry $archive "xl/_rels/workbook.xml.rels" $workbookRelsXml
Add-ZipEntry $archive "xl/styles.xml" $stylesXml
Add-ZipEntry $archive "xl/worksheets/sheet1.xml" $sheetXml

$archive.Dispose()
$zipStream.Dispose()

Write-Host "Successfully generated: $OutputXlsx ($totalRows data rows)"
