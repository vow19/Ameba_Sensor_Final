$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$out = Join-Path $project 'output\word'
$qa = Join-Path $project '.build\word-preview'
New-Item -ItemType Directory -Force -Path $out,$qa | Out-Null
$source = Get-Content (Join-Path $PSScriptRoot 'FINAL_PROGRESS_REPORT.md') -Raw -Encoding UTF8
$blocks = [regex]::Split($source.Trim(), '\r?\n\s*\r?\n')
$items = @()
foreach ($block in $blocks) {
    foreach ($line in ($block -split '\r?\n')) {
        $kind = 'body'
        $text = $line.Trim()
        if ($text.StartsWith('# ')) { $kind = 'title'; $text = '工地危險區域接近警示系統' }
        elseif ($text.StartsWith('## ')) { $kind = 'heading'; $text = $text.Substring(3).Replace('、',' ') }
        elseif ($text.StartsWith('### ')) { $kind = 'subheading'; $text = $text.Substring(4) -replace '^\d+\.\s*',''; $text = $text.Replace('（',' ').Replace('）','') }
        elseif ($text.StartsWith('- ')) { $text = '• ' + $text.Substring(2) }
        $text = $text.Replace('**','').Replace('`','')
        $items += [pscustomobject]@{ Kind=$kind; Text=$text }
    }
}
$word = $null
$doc = $null
try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0
    $doc = $word.Documents.Add()
    $doc.PageSetup.PageWidth = $word.CentimetersToPoints(21)
    $doc.PageSetup.PageHeight = $word.CentimetersToPoints(29.7)
    $doc.PageSetup.TopMargin = $word.CentimetersToPoints(2.3)
    $doc.PageSetup.BottomMargin = $word.CentimetersToPoints(2.3)
    $doc.PageSetup.LeftMargin = $word.CentimetersToPoints(2.5)
    $doc.PageSetup.RightMargin = $word.CentimetersToPoints(2.5)
    $doc.Content.Text = (($items | ForEach-Object { $_.Text }) -join "`r") + "`r"
    $normal = $doc.Styles.Item(-1)
    $normal.Font.Name = 'Times New Roman'
    $normal.Font.NameFarEast = '新細明體'
    $normal.Font.Size = 12
    $normal.Font.Color = 0
    $normal.ParagraphFormat.LineSpacingRule = 1
    $normal.ParagraphFormat.SpaceAfter = 6
    $normal.ParagraphFormat.WidowControl = -1
    $doc.Content.Style = $normal
    for ($i=0; $i -lt $items.Count; $i++) {
        $p = $doc.Paragraphs.Item($i+1)
        switch ($items[$i].Kind) {
            'title' { $p.Range.Style = $doc.Styles.Item(-63); $p.Range.Font.Size=20; $p.Format.Alignment=1; $p.Format.SpaceAfter=12; $p.Format.KeepWithNext=-1 }
            'heading' { $p.Range.Style = $doc.Styles.Item(-2); $p.Range.Font.Size=14; $p.Format.SpaceBefore=12; $p.Format.SpaceAfter=6; $p.Format.KeepWithNext=-1 }
            'subheading' { $p.Range.Style = $doc.Styles.Item(-3); $p.Range.Font.Size=12; $p.Format.SpaceBefore=8; $p.Format.SpaceAfter=4; $p.Format.KeepWithNext=-1 }
        }
        $p.Range.Font.Name = 'Times New Roman'
        $p.Range.Font.NameFarEast = '新細明體'
        $p.Range.Font.Color = 0
        if ($items[$i].Kind -ne 'body') { $p.Range.Font.Bold = -1 }
        $p.Format.WidowControl = -1
        if ($i -eq 1 -or $i -eq 2) { $p.Format.Alignment=1; $p.Format.KeepWithNext=-1 }
        if ($items[$i].Text -match '^\d+\. .*https://') { $p.Range.Font.Size=10 }
    }
    $footer = $doc.Sections.Item(1).Footers.Item(1).Range
    $footer.ParagraphFormat.Alignment = 1
    $footer.Font.Size = 10
    $footer.Text = '第 '
    $end = $footer.Duplicate
    $end.Collapse(0)
    $end.MoveEnd(1,-1) | Out-Null
    $doc.Sections.Item(1).Footers.Item(1).PageNumbers.Add(1,$true) | Out-Null
    $doc.Repaginate()
    $doc.Fields.Update() | Out-Null
    $path = Join-Path $out '工地接近警示_期末階段報告.docx'
    $pdf = Join-Path $qa 'word-render.pdf'
    $doc.SaveAs2([string]$path,16)
    $doc.ExportAsFixedFormat($pdf,17)
    Write-Output "DOCX: $path"
    Write-Output "QA PDF: $pdf"
    Write-Output "Pages: $($doc.ComputeStatistics(2))"
} finally {
    if ($doc) { $doc.Close(0) }
    if ($word) { $word.Quit() }
}
