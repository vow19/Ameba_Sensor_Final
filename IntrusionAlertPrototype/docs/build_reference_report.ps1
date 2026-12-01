$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path (Split-Path -Parent $root) 'report\工地接近警示_期末階段報告_期中風格版.docx'
$script:body = [Text.StringBuilder]::new()
function EscapeXml([string]$s) { [Security.SecurityElement]::Escape($s) }
function P([string]$text,[string]$style='Normal') {
    $e=EscapeXml $text
    [void]$script:body.Append("<w:p><w:pPr><w:pStyle w:val='$style'/></w:pPr><w:r><w:t xml:space='preserve'>$e</w:t></w:r></w:p>")
}
function Add-Heading([string]$text) { P $text 'Heading1' }
function B([string]$text) { P ('➢ '+$text) 'Bullet' }
function Page { [void]$script:body.Append('<w:p><w:r><w:br w:type="page"/></w:r></w:p>') }
function T($headers,$rows,$widths) {
    [void]$script:body.Append('<w:tbl><w:tblPr><w:tblW w:w="9000" w:type="dxa"/><w:tblLayout w:type="fixed"/><w:tblBorders><w:top w:val="single" w:sz="5" w:color="AAB8CB"/><w:left w:val="single" w:sz="5" w:color="AAB8CB"/><w:bottom w:val="single" w:sz="5" w:color="AAB8CB"/><w:right w:val="single" w:sz="5" w:color="AAB8CB"/><w:insideH w:val="single" w:sz="4" w:color="AAB8CB"/><w:insideV w:val="single" w:sz="4" w:color="AAB8CB"/></w:tblBorders><w:tblCellMar><w:top w:w="70" w:type="dxa"/><w:left w:w="100" w:type="dxa"/><w:bottom w:w="70" w:type="dxa"/><w:right w:w="100" w:type="dxa"/></w:tblCellMar></w:tblPr><w:tblGrid>')
    foreach($width in $widths){[void]$script:body.Append("<w:gridCol w:w='$width'/>")}
    [void]$script:body.Append('</w:tblGrid>')
    $all=@(,$headers)+$rows
    for($r=0;$r -lt $all.Count;$r++){
        $fill=if($r -eq 0){'4472C4'}elseif($r%2 -eq 1){'E8EFF8'}else{'FFFFFF'}
        $color=if($r -eq 0){'FFFFFF'}else{'111111'}
        $bold=if($r -eq 0){'<w:b/>'}else{''}
        $repeat=if($r -eq 0){'<w:tblHeader/>'}else{''}
        [void]$script:body.Append("<w:tr><w:trPr><w:cantSplit/>$repeat</w:trPr>")
        for($c=0;$c -lt $headers.Count;$c++){
            $e=EscapeXml ([string]$all[$r][$c]);$width=$widths[$c]
            [void]$script:body.Append("<w:tc><w:tcPr><w:tcW w:w='$width' w:type='dxa'/><w:shd w:fill='$fill'/><w:vAlign w:val='center'/></w:tcPr><w:p><w:pPr><w:pStyle w:val='TableText'/></w:pPr><w:r><w:rPr>$bold<w:color w:val='$color'/></w:rPr><w:t>$e</w:t></w:r></w:p></w:tc>")
        }
        [void]$script:body.Append('</w:tr>')
    }
    [void]$script:body.Append('</w:tbl>')
    P '' 'Spacer'
}

$script:reportImages = [Collections.Generic.List[string]]::new()
function Add-ReportImage([string]$name) {
    $script:reportImages.Add($name)
    $id=$script:reportImages.Count
    $rel='img'+$id
    [void]$script:body.Append("<w:p><w:pPr><w:jc w:val='center'/><w:keepNext/><w:spacing w:after='50' w:line='240' w:lineRule='auto'/></w:pPr><w:r><w:drawing><wp:inline xmlns:wp='http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing' distT='0' distB='0' distL='0' distR='0'><wp:extent cx='5588000' cy='3143250'/><wp:docPr id='$id' name='$name'/><a:graphic xmlns:a='http://schemas.openxmlformats.org/drawingml/2006/main'><a:graphicData uri='http://schemas.openxmlformats.org/drawingml/2006/picture'><pic:pic xmlns:pic='http://schemas.openxmlformats.org/drawingml/2006/picture'><pic:nvPicPr><pic:cNvPr id='$id' name='$name'/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed='$rel'/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x='0' y='0'/><a:ext cx='5588000' cy='3143250'/></a:xfrm><a:prstGeom prst='rect'><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>")
}
P '讓 Ameba 看懂生活 — 影像與距離感測實作' 'Title'
P '期末階段報告：工地危險區域接近警示系統' 'Subtitle'
P '物聯網概論與應用　｜　組別、姓名與學號：待填' 'Meta'
P '本次進度：真人實作展示與超聲波資料顯示' 'Meta'
Add-Heading '一、專題延伸與實作目標'
P '本組期中以「危險區域入侵提醒器」為主題，使用 AMB82-MINI 的人物辨識功能，判斷人物是否進入畫面中的警戒區域。期末延續原有架構，加入老師提供的超聲波模組，讓系統除了呈現人物辨識結果，也能顯示前方實體物體的距離。'
P '本階段已完成感測器介接、距離顯示與真人初步展示。自行錄製的影片可見人物框、警戒狀態及距離變化；固定距離精度與異常原因仍需補測。'
Add-Heading '二、使用情境與問題需求'
B '使用情境：將感測器固定在模擬工地設備旁或警戒邊界，朝向人員可能接近的方向。'
B '問題需求：影像中的警戒區域只能提供畫面位置判斷，仍需另外量測前方反射物的實體距離。'
B '驗證進度：先前以 GaHu-Video 進行螢幕測試，現已改拍室內真人走動；超聲波仍只提供反射物距離，未證明讀值屬於該人物。'
Add-Heading '三、材料與開發環境'
T @('材料／工具','用途') @(
    ,@('AMB82-MINI 與 Camera','執行人物辨識、警戒區域判斷及資料顯示')
    ,@('課堂提供的 HC-SR04 模組','讀取超聲波回波時間，換算前方反射物距離')
    ,@('杜邦線、麵包板、USB 線','連接供電、GND、Trig 與 Echo')
    ,@('電腦螢幕、捲尺','播放測試影片，提供實體測距目標與參考距離')
    ,@('Arduino IDE、Serial Monitor','編譯與燒錄程式，查看並記錄距離數據')
    ,@('網頁、VLC、ChatGPT／Codex','觀看辨識與距離資訊，協助程式與文件整理')
) @(3000,6000)
Add-Heading '四、系統架構'
P '影像流程沿用期中設計；新增的超聲波資料則透過 Serial、網頁及影像文字顯示。目前警報仍依人物與 ROI 判斷，尚未將距離加入警報條件。'
P 'Camera → 人物辨識 → ROI 判斷 → SAFE／WARNING、LED' 'Flow'
P '超聲波模組 → Echo 時間換算 → Serial／網頁／影像距離文字' 'Flow'
P '圖 1　影像判斷與距離讀取為兩條獨立資料流程' 'Caption'
Page

Add-Heading '五、感測器原理與硬體接線'
P '選用課堂提供、正面標示 HC-SR04 的模組，主要考量是已有材料及教材可參考，且讀值能以公分呈現，方便和捲尺比較。現階段不需另外購買其他感測器。'
P '開發板向 Trig 送出約 10 微秒的高電位後，模組發出超聲波。Echo 的高電位時間對應聲波來回所需時間，程式依下式換算距離：'
P '距離（cm）＝ Echo 時間（μs）× 0.0343 ÷ 2' 'Flow'
P '除以 2 是因為聲波需要往返一次。本版以音速約 343 m/s 換算，尚未加入溫度補償。2–400 cm 作為程式合理性篩選範圍，不代表已驗證手上模組在 3.3V 下的完整量程與精度。'
T @('模組接腳','開發板接點','功能') @(
    ,@('VCC','VDD33（3.3V）','沿用老師教材的課堂供電方式')
    ,@('GND','GND','感測器與開發板共地')
    ,@('Trig','板上標示 2','由開發板送出量測觸發訊號')
    ,@('Echo','板上標示 1','由開發板讀取回波脈衝時間')
) @(1400,2400,5200)
P '接線依老師 11/26 教材，GPIO 1、2 指板上的印刷編號。目前未啟用這兩腳共用的 SPI1。一般 HC-SR04 文件標示 5V，因此課堂模組的確切版本與 3.3V 額定規格仍待確認；若改用 5V，Echo 不可直接沿用目前接法，需確認電壓並分壓或轉換電位。接線前先斷電。'
P '接線照片：待加入本次接線照片，對照 VDD33、GND、Trig 2 與 Echo 1。' 'Caption'
Add-Heading '六、主要程式設計說明'
T @('模組','程式設計／作用') @(
    ,@('獨立測距版','UltrasonicDistanceCheck.ino：不使用 Wi-Fi 或攝影機，先確認接線及數值；Serial 設為 115200。')
    ,@('整合版','IntrusionAlertPrototype.ino：Wi-Fi 帳密直接填在本檔最上方；連線後約每 250 ms 測距，保留人物辨識與 ROI。')
    ,@('距離換算','讀取 Echo 脈衝後換算公分；保留原始換算值，未加入平均或中位數濾波。')
    ,@('狀態處理','OK、NO_ECHO、OUT_OF_RANGE、WAITING、STALE；超過 1.5 秒沒有新資料視為過期。')
    ,@('顯示與記錄','有效時顯示距離；無效時網頁顯示「—」，JSON 為 null，Serial 距離欄位留空。')
) @(2100,6900)
P 'Serial 格式：DIST,開機毫秒,樣本編號,Echo微秒,距離公分,狀態。距離請由 Serial 保存；原有歷史 CSV 仍是入侵事件紀錄。pulseIn 設定 30000 μs 逾時，但依目前 Core 實作，異常時單次可能約 60 ms，整合後仍需觀察影像流暢度。'
Page

. (Join-Path $PSScriptRoot 'video_report_sections.ps1')

$styles=@'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:eastAsia="微軟正黑體"/><w:sz w:val="21"/><w:color w:val="111111"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="90" w:line="315" w:lineRule="exact"/><w:widowControl/></w:pPr></w:pPrDefault></w:docDefaults>
<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>
<w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/><w:basedOn w:val="Normal"/><w:pPr><w:jc w:val="center"/><w:keepNext/><w:spacing w:before="0" w:after="100" w:line="400" w:lineRule="exact"/></w:pPr><w:rPr><w:b/><w:color w:val="24477C"/><w:sz w:val="30"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Subtitle"><w:name w:val="Subtitle"/><w:basedOn w:val="Normal"/><w:pPr><w:jc w:val="center"/><w:keepNext/></w:pPr><w:rPr><w:b/><w:sz w:val="24"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Meta"><w:name w:val="Metadata"/><w:basedOn w:val="Normal"/><w:pPr><w:jc w:val="center"/><w:keepNext/><w:spacing w:after="60"/></w:pPr><w:rPr><w:sz w:val="20"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:keepLines/><w:outlineLvl w:val="0"/><w:spacing w:before="150" w:after="70" w:line="330" w:lineRule="exact"/></w:pPr><w:rPr><w:b/><w:color w:val="24477C"/><w:sz w:val="24"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Bullet"><w:name w:val="Bullet text"/><w:basedOn w:val="Normal"/><w:pPr><w:ind w:left="200" w:hanging="200"/></w:pPr></w:style>
<w:style w:type="paragraph" w:styleId="TableText"><w:name w:val="Table text"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="0" w:line="260" w:lineRule="exact"/></w:pPr><w:rPr><w:sz w:val="20"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Caption"><w:name w:val="Caption"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="70" w:line="260" w:lineRule="exact"/></w:pPr><w:rPr><w:sz w:val="18"/><w:color w:val="52657C"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Flow"><w:name w:val="Flow"/><w:basedOn w:val="Normal"/><w:pPr><w:jc w:val="center"/><w:keepNext/><w:spacing w:after="50"/></w:pPr><w:rPr><w:b/><w:color w:val="24477C"/><w:sz w:val="20"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Reference"><w:name w:val="Reference"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="40" w:line="270" w:lineRule="exact"/></w:pPr><w:rPr><w:sz w:val="19"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="URL"><w:name w:val="URL"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="60" w:line="230" w:lineRule="exact"/><w:wordWrap/></w:pPr><w:rPr><w:sz w:val="16"/><w:color w:val="24477C"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Spacer"><w:name w:val="Spacer"/><w:pPr><w:spacing w:after="0" w:line="40" w:lineRule="exact"/></w:pPr><w:rPr><w:sz w:val="2"/></w:rPr></w:style>
</w:styles>
'@
$document='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><w:body>'+$script:body.ToString()+'<w:sectPr><w:footerReference w:type="default" r:id="rId2"/><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1190" w:right="1453" w:bottom="1134" w:left="1453" w:header="567" w:footer="567"/></w:sectPr></w:body></w:document>'
$parts=@{
 '[Content_Types].xml'='<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/><Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/></Types>'
 '_rels/.rels'='<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
 'word/document.xml'=$document
 'word/styles.xml'=$styles
 'word/_rels/document.xml.rels'='<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/></Relationships>'
 'word/footer1.xml'='<?xml version="1.0" encoding="UTF-8"?><w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:p><w:pPr><w:jc w:val="center"/></w:pPr><w:r><w:rPr><w:sz w:val="18"/><w:color w:val="666666"/></w:rPr><w:fldChar w:fldCharType="begin"/></w:r><w:r><w:instrText> PAGE </w:instrText></w:r><w:r><w:fldChar w:fldCharType="end"/></w:r></w:p></w:ftr>'
}
$parts['[Content_Types].xml']=$parts['[Content_Types].xml'].Replace('</Types>','<Default Extension="jpg" ContentType="image/jpeg"/></Types>')
$rels=''
for($i=0;$i -lt $script:reportImages.Count;$i++){
    $name=$script:reportImages[$i];$id=$i+1
    $rels+="<Relationship Id='img$id' Type='http://schemas.openxmlformats.org/officeDocument/2006/relationships/image' Target='media/$name'/>"
    $parts['word/media/'+$name]=[IO.File]::ReadAllBytes((Join-Path (Split-Path -Parent $root) "evidence\frames\$name"))
}
$parts['word/_rels/document.xml.rels']=$parts['word/_rels/document.xml.rels'].Replace('</Relationships>',$rels+'</Relationships>')
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $out) | Out-Null
$stream=[IO.File]::Open($out,[IO.FileMode]::Create)
$zip=[IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create)
try { foreach($name in $parts.Keys){$entry=$zip.CreateEntry($name);if($parts[$name] -is [byte[]]){$es=$entry.Open();$es.Write($parts[$name],0,$parts[$name].Length);$es.Dispose()}else{$writer=[IO.StreamWriter]::new($entry.Open(),[Text.UTF8Encoding]::new($false));$writer.Write($parts[$name]);$writer.Dispose()}} } finally {$zip.Dispose();$stream.Dispose()}
Write-Output $out
