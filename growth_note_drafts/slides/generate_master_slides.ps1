$ErrorActionPreference = 'Stop'
$csvPath = "C:\Users\kk29s\.gemini\antigravity\brain\56320616-d522-49e9-8c3f-26215015b7a6\scratch\competitor_sheet.csv"
$outHtml = Join-Path $PSScriptRoot "master_presentation.html"
$outPdf = Join-Path $PSScriptRoot "Master_Growth_Strategy_Slides.pdf"

$csv = Import-Csv $csvPath -Encoding UTF8 -Header "No","CategoryLarge","CategorySmall","CheckItem","Eval","Note","SelfStatus","Reason","Improvement","Schedule" | Select-Object -Skip 2

$html = "<!DOCTYPE html><html><head><meta charset='utf-8'>"
$html += "<style>"
$html += "@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700;900&display=swap');"
$html += "@page { size: 1920px 1080px; margin: 0; }"
$html += "body { margin: 0; padding: 0; background: linear-gradient(135deg, #0f172a 0%, #1e1b4b 100%); color: #f8fafc; font-family: 'Noto Sans JP', sans-serif; -webkit-print-color-adjust: exact; }"
$html += ".slide { width: 1920px; height: 1080px; page-break-after: always; display: flex; flex-direction: column; justify-content: center; align-items: center; padding: 120px; box-sizing: border-box; overflow: hidden; position: relative; }"
$html += ".title-slide { background: linear-gradient(135deg, #000000 0%, #172554 100%); }"
$html += ".chapter-slide { background: linear-gradient(135deg, #881337 0%, #4c0519 100%); }"
$html += ".item-slide { background: linear-gradient(135deg, #0f172a 0%, #020617 100%); }"
$html += "h1 { font-size: 7rem; font-weight: 900; line-height: 1.3; margin: 0 0 40px 0; text-align: center; letter-spacing: 2px; }"
$html += "h2 { font-size: 5rem; font-weight: 700; color: #38bdf8; margin: 0 0 40px 0; text-align: center; }"
$html += "p { font-size: 4rem; line-height: 1.6; text-align: center; margin: 30px 0; font-weight: 700; }"
$html += ".glass { background: rgba(255, 255, 255, 0.05); backdrop-filter: blur(20px); border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 40px; padding: 100px; width: 90%; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5); display: flex; flex-direction: column; justify-content: center; align-items: center; }"
$html += ".badge { background: #e11d48; color: white; padding: 15px 40px; border-radius: 50px; font-size: 3rem; font-weight: bold; margin-bottom: 50px; display: inline-block; box-shadow: 0 10px 15px -3px rgba(225, 29, 72, 0.5); }"
$html += ".accent { color: #facc15; }"
$html += ".sub-text { font-size: 3rem; color: #94a3b8; margin-top: 50px; }"
$html += "</style></head><body>"

$html += "<div class='slide title-slide'><div class='glass'><div class='badge'>Growth Note Master Deck</div>"
$html += "<h1>「事業戦略の完全網羅」</h1><p class='accent'>50のチェックリストと3つのフェーズ</p><p class='sub-text'>1 slide = 1 message</p></div></div>"


foreach ($row in $csv) {
    if ([string]::IsNullOrWhiteSpace($row.No)) { continue }
    $no = [int]$row.No

    $chapterName = ""
    if ($no -eq 1) { $chapterName = "第1章：ドメイン選定と事業の前提" }
    elseif ($no -eq 21) { $chapterName = "第2章：0→1のローンチと営業" }
    elseif ($no -eq 16) { $chapterName = "第3章：1→10のスケールと仕組み化" }
    
    if ($chapterName -ne "") {
        $html += "<div class='slide chapter-slide'><h1>$chapterName</h1><p>次のステージへ進むための必須要件</p></div>"
    }

    $catSmall = $row.CategorySmall
    $check = $row.CheckItem
    $evalStr = $row.Eval
    $level5 = ""
    if ($evalStr -match "5:\s*([^\n]+)") {
        $level5 = $matches[1].Trim()
    }

    $html += "<div class='slide item-slide'><h2>$catSmall</h2><p class='sub-text'>Item $no / 50</p></div>"
    $html += "<div class='slide'><div class='glass'><p>Q. $check</p></div></div>"

    if ($level5 -ne "") {
        $html += "<div class='slide'><div class='glass'><div class='badge'>目指すべき状態</div><p class='accent'>「$level5」</p></div></div>"
    }
}

$html += "<div class='slide title-slide'><h1>The End</h1><p>仕組み化から逃げない企業だけが勝つ</p></div>"
$html += "</body></html>"

Set-Content -Path $outHtml -Value $html -Encoding UTF8

Write-Host "HTML generated. Printing to PDF using Edge..."
$edgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
$htmlUrl = "file:///" + $outHtml.Replace("\", "/")

$p = Start-Process -FilePath $edgePath -ArgumentList "--headless","--disable-gpu","--print-to-pdf=`"$outPdf`"","`"$htmlUrl`"" -Wait -PassThru

if (Test-Path $outPdf) {
    Write-Host "Successfully generated Master PDF at $outPdf"
} else {
    Write-Host "Failed to generate PDF."
}
