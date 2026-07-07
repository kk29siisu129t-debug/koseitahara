$ErrorActionPreference = 'Stop'
$mdFiles = @("01_domain.md", "02_launch.md", "03_scale.md")
$outHtml = Join-Path $PSScriptRoot "umada_presentation.html"
$outPdf = Join-Path $PSScriptRoot "Master_Growth_Strategy_Slides_Umada.pdf"

$images = @(
    "C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/umada_bg_road_1779761512473.png",
    "C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/umada_bg_team_1779761534751.png",
    "C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/chapter1_domain_moat_1779752663972.png",
    "C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/chapter2_launch_team_1779752683076.png",
    "C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/chapter3_scale_system_1779752701566.png"
)

$html = @"
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@700;900&display=swap');
@page { size: 1920px 1080px; margin: 0; }
body { margin: 0; padding: 0; font-family: 'Noto Sans JP', sans-serif; -webkit-print-color-adjust: exact; background-color: #f3f4f6; }
.slide { width: 1920px; height: 1080px; page-break-after: always; display: flex; flex-direction: column; justify-content: center; align-items: center; box-sizing: border-box; overflow: hidden; position: relative; }
h1 { font-size: 5rem; font-weight: 900; line-height: 1.4; text-align: center; margin: 0; letter-spacing: 2px;}
h2 { font-size: 3.5rem; font-weight: 700; line-height: 1.5; text-align: center; margin: 0; color: #475569; }
p { font-size: 3.2rem; line-height: 1.6; text-align: left; margin: 15px 0; font-weight: 700; color: #334155; }
ul { font-size: 3.2rem; line-height: 1.6; font-weight: 700; color: #334155; text-align: left; max-width: 80%; }
li { margin-bottom: 20px; }

/* Standard */
.slide-standard { background-color: #f8fafc; padding: 100px; }
.card { background: #ffffff; border: 1px solid #e2e8f0; border-top: 12px solid #0f172a; border-radius: 20px; box-shadow: 0 25px 50px -12px rgba(0,0,0,0.08); padding: 100px; width: 85%; max-width: 1600px; display: flex; flex-direction: column; justify-content: center; align-items: center; }

/* Q Layout */
.slide-q { background: #ffffff; color: #0f172a; padding: 120px; }
.slide-q::before { content: 'Q.'; font-size: 45rem; font-weight: 900; color: #f1f5f9; position: absolute; top: -150px; left: -50px; z-index: -1; line-height: 1; }

/* A Layout */
.slide-a { color: #ffffff; padding: 120px; background-size: cover; background-position: center; background-color: #0f172a; }
.slide-a::after { content: ''; position: absolute; top: 0; left: 0; right: 0; bottom: 0; background: rgba(15, 23, 42, 0.6); z-index: 1; }
.slide-a::before { content: 'A.'; font-size: 45rem; font-weight: 900; color: rgba(255,255,255,0.15); position: absolute; top: -150px; left: -50px; z-index: 2; line-height: 1; }
.slide-a h1, .slide-a h2, .slide-a p { position: relative; z-index: 3; color: #ffffff; text-shadow: 0 4px 20px rgba(0,0,0,0.9); }

/* Split Layout */
.slide-split { display: flex; flex-direction: row; justify-content: flex-start; padding: 0; background: #0f172a;}
.slide-split .left { width: 50%; height: 100%; background-size: cover; background-position: center; }
.slide-split .right { width: 50%; height: 100%; display: flex; flex-direction: column; justify-content: center; align-items: flex-start; padding: 120px; color: #ffffff; }
.slide-split .right h1 { text-align: left; font-size: 4.5rem; color: #ffffff; }

</style>
</head>
<body>
"@

$imgIdx = 0

foreach ($file in $mdFiles) {
    $fullPath = Join-Path $PSScriptRoot $file
    if (-not (Test-Path $fullPath)) { continue }
    
    $content = Get-Content $fullPath -Raw -Encoding UTF8
    
    # Simple block parser by double newline
    $blocks = $content -split "(?m)\n\n"
    
    foreach ($block in $blocks) {
        $block = $block.Trim()
        if ([string]::IsNullOrWhiteSpace($block)) { continue }
        if ($block -match "^```") { continue } # Skip mermaid/code blocks for simplicity

        if ($block -match "^# (.*)") {
            # H1 -> Split Slide (Chapter Title)
            $title = $matches[1]
            $bg = $images[$imgIdx % $images.Length]
            $imgIdx++
            $html += "<div class='slide slide-split'><div class='left' style='background-image: url(`"$bg`");'></div><div class='right'><h1>$title</h1></div></div>`n"
        }
        elseif ($block -match "^## (.*)") {
            # H2 -> Q Slide
            $title = $matches[1]
            $html += "<div class='slide slide-q'><h1>$title</h1></div>`n"
        }
        elseif ($block -match "^### (.*)") {
            # H3 -> A Slide
            $title = $matches[1]
            $bg = $images[$imgIdx % $images.Length]
            $imgIdx++
            $html += "<div class='slide slide-a' style='background-image: url(`"$bg`");'><h1>$title</h1></div>`n"
        }
        elseif ($block -match "^[\*\-]\s") {
            # List -> Standard Slide with list
            $html += "<div class='slide slide-standard'><div class='card text-left'>"
            $lines = $block -split "`n"
            $html += "<ul>"
            foreach ($line in $lines) {
                if ($line -match "^[\*\-]\s*(.*)") {
                    $html += "<li>" + $matches[1] + "</li>"
                } elseif ($line -match "^[0-9]+\.\s*(.*)") {
                    $html += "<li>" + $matches[1] + "</li>"
                }
            }
            $html += "</ul></div></div>`n"
        }
        else {
            # Paragraph -> Break into sentences for 1-slide-1-message
            $sentences = $block -split "。"
            $groupedText = ""
            $count = 0
            
            foreach ($sentence in $sentences) {
                $s = $sentence.Trim()
                if ([string]::IsNullOrWhiteSpace($s)) { continue }
                $s += "。"
                
                # Highlight bold text
                $s = $s -replace "\*\*(.*?)\*\*", "<span style='color: #2563eb;'>`$1</span>"
                
                $groupedText += "<p>" + $s + "</p>"
                $count++
                
                # Max 2-3 sentences per slide to keep font huge
                if ($count -ge 2) {
                    $html += "<div class='slide slide-standard'><div class='card'>$groupedText</div></div>`n"
                    $groupedText = ""
                    $count = 0
                }
            }
            if ($count -gt 0) {
                $html += "<div class='slide slide-standard'><div class='card'>$groupedText</div></div>`n"
            }
        }
    }
}

$html += "</body></html>"
Set-Content -Path $outHtml -Value $html -Encoding UTF8

Write-Host "HTML generated. Printing to PDF using Edge..."
$edgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
$htmlUrl = "file:///" + $outHtml.Replace("\", "/")

Start-Process -FilePath $edgePath -ArgumentList "--headless","--disable-gpu","--print-to-pdf=`"$outPdf`"","`"$htmlUrl`"" -Wait -PassThru

if (Test-Path $outPdf) {
    Write-Host "Successfully generated Umada PDF at $outPdf"
} else {
    Write-Host "Failed to generate PDF."
}
