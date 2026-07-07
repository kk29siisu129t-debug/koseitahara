$ErrorActionPreference = 'Stop'
$mdPath = Join-Path $PSScriptRoot "master_slides.md"
$outHtml = Join-Path $PSScriptRoot "master_presentation.html"
$outPdf = Join-Path $PSScriptRoot "Master_Growth_Strategy_Slides.pdf"

$content = Get-Content $mdPath -Raw -Encoding UTF8
$slidesText = $content -split "(?m)^---$"

$html = "<!DOCTYPE html><html><head><meta charset='utf-8'>"
$html += "<style>"
$html += "@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700;900&display=swap');"
$html += "@page { size: 1920px 1080px; margin: 0; }"
$html += "body { margin: 0; padding: 0; background: linear-gradient(135deg, #0f172a 0%, #1e1b4b 100%); color: #f8fafc; font-family: 'Noto Sans JP', sans-serif; -webkit-print-color-adjust: exact; }"
$html += ".slide { width: 1920px; height: 1080px; page-break-after: always; display: flex; flex-direction: column; justify-content: center; align-items: center; padding: 120px; box-sizing: border-box; overflow: hidden; position: relative; }"
$html += ".title-slide { background: linear-gradient(135deg, #000000 0%, #172554 100%); }"
$html += ".chapter-slide { background: linear-gradient(135deg, #881337 0%, #4c0519 100%); }"
$html += "h1 { font-size: 7rem; font-weight: 900; line-height: 1.3; margin: 0 0 40px 0; text-align: center; letter-spacing: 2px; }"
$html += "h2 { font-size: 5rem; font-weight: 700; color: #38bdf8; margin: 0 0 40px 0; text-align: center; }"
$html += "p { font-size: 4rem; line-height: 1.6; text-align: center; margin: 30px 0; font-weight: 700; }"
$html += ".glass { background: rgba(255, 255, 255, 0.05); backdrop-filter: blur(20px); border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 40px; padding: 100px; width: 90%; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5); display: flex; flex-direction: column; justify-content: center; align-items: center; }"
$html += ".badge { background: #e11d48; color: white; padding: 15px 40px; border-radius: 50px; font-size: 3rem; font-weight: bold; margin-bottom: 50px; display: inline-block; box-shadow: 0 10px 15px -3px rgba(225, 29, 72, 0.5); }"
$html += "</style></head><body>"

$isFirst = $true
foreach ($text in $slidesText) {
    $slideText = $text.Trim()
    if ([string]::IsNullOrWhiteSpace($slideText)) { continue }

    # Simple markdown to HTML conversion
    $slideHtml = ""
    $lines = $slideText -split "`n"
    foreach ($line in $lines) {
        $line = $line.Trim()
        if ($line -match "^#\s+(.*)") {
            $slideHtml += "<h1>" + $matches[1] + "</h1>"
        } elseif ($line -match "^##\s+(.*)") {
            $slideHtml += "<h2>" + $matches[1] + "</h2>"
        } elseif ($line -match "^[0-9]+\.\s+\*\*(.*)\*\*") {
            $slideHtml += "<h2>" + $matches[1] + "</h2>"
        } elseif ($line -match "^\*\*(.*)\*\*") {
            $slideHtml += "<p style='color:#facc15; font-size:5rem;'>" + $matches[1] + "</p>"
        } elseif ([string]::IsNullOrWhiteSpace($line)) {
            continue
        } else {
            $slideHtml += "<p>" + $line + "</p>"
        }
    }

    if ($isFirst) {
        $html += "<div class='slide title-slide'><div class='glass'>" + $slideHtml + "</div></div>"
        $isFirst = $false
    } elseif ($slideText -match "【第[1-3]章】") {
        $html += "<div class='slide chapter-slide'><div class='glass'>" + $slideHtml + "</div></div>"
    } else {
        $html += "<div class='slide'><div class='glass'>" + $slideHtml + "</div></div>"
    }
}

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
