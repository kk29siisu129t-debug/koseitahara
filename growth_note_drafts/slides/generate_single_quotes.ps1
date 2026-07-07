$ErrorActionPreference = 'Stop'
$mdFiles = @('..\01_domain.md', '..\02_launch.md', '..\03_scale.md')
$outHtml = Join-Path $PSScriptRoot 'umada_presentation.html'
$outPdf = Join-Path $PSScriptRoot 'Master_Growth_Strategy_Slides_Umada.pdf'

$images = @(
    'C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/umada_bg_road_1779761512473.png',
    'C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/umada_bg_team_1779761534751.png',
    'C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/chapter1_domain_moat_1779752663972.png',
    'C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/chapter2_launch_team_1779752683076.png',
    'C:/Users/kk29s/.gemini/antigravity/brain/56320616-d522-49e9-8c3f-26215015b7a6/chapter3_scale_system_1779752701566.png'
)

$hashChar = [char]35
$h1Regex = '^' + $hashChar + ' (.*)'
$h2Regex = '^' + $hashChar + $hashChar + ' (.*)'
$h3Regex = '^' + $hashChar + $hashChar + $hashChar + ' (.*)'

$html = '<!DOCTYPE html><html><head><meta charset="utf-8"><style>'
$html += '@import url("https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@700;900&display=swap");'
$html += '@page { size: 1920px 1080px; margin: 0; }'
$html += 'body { margin: 0; padding: 0; font-family: "Noto Sans JP", sans-serif; -webkit-print-color-adjust: exact; background-color: ' + $hashChar + 'f3f4f6; }'
$html += '.slide { width: 1920px; height: 1080px; page-break-after: always; display: flex; flex-direction: column; justify-content: center; align-items: center; box-sizing: border-box; overflow: hidden; position: relative; }'
$html += 'h1 { font-size: 5.5rem; font-weight: 900; line-height: 1.4; text-align: center; margin: 0; letter-spacing: 2px;}'
$html += 'h2 { font-size: 4rem; font-weight: 700; line-height: 1.5; text-align: center; margin: 0; color: ' + $hashChar + '475569; }'
$html += 'p { font-size: 3.8rem; line-height: 1.6; text-align: left; margin: 15px 0; font-weight: 700; color: ' + $hashChar + '334155; }'
$html += 'ul { font-size: 3.8rem; line-height: 1.6; font-weight: 700; color: ' + $hashChar + '334155; text-align: left; max-width: 80%; }'
$html += 'li { margin-bottom: 20px; }'
$html += '.slide-standard { background-color: ' + $hashChar + 'f8fafc; padding: 100px; }'
$html += '.card { background: ' + $hashChar + 'ffffff; border: 1px solid ' + $hashChar + 'e2e8f0; border-top: 12px solid ' + $hashChar + '0f172a; border-radius: 20px; box-shadow: 0 25px 50px -12px rgba(0,0,0,0.08); padding: 120px 100px; width: 85%; max-width: 1600px; display: flex; flex-direction: column; justify-content: center; align-items: center; }'
$html += '.slide-q { background: ' + $hashChar + 'ffffff; color: ' + $hashChar + '0f172a; padding: 120px; }'
$html += '.slide-q::before { content: "Q."; font-size: 45rem; font-weight: 900; color: ' + $hashChar + 'f1f5f9; position: absolute; top: -150px; left: -50px; z-index: -1; line-height: 1; }'
$html += '.slide-a { color: ' + $hashChar + 'ffffff; padding: 120px; background-size: cover; background-position: center; background-color: ' + $hashChar + '0f172a; }'
$html += '.slide-a::after { content: ""; position: absolute; top: 0; left: 0; right: 0; bottom: 0; background: rgba(15, 23, 42, 0.6); z-index: 1; }'
$html += '.slide-a::before { content: "A."; font-size: 45rem; font-weight: 900; color: rgba(255,255,255,0.15); position: absolute; top: -150px; left: -50px; z-index: 2; line-height: 1; }'
$html += '.slide-a h1, .slide-a h2, .slide-a p { position: relative; z-index: 3; color: ' + $hashChar + 'ffffff; text-shadow: 0 4px 20px rgba(0,0,0,0.9); }'
$html += '.slide-split { display: flex; flex-direction: row; justify-content: flex-start; padding: 0; background: ' + $hashChar + '0f172a;}'
$html += '.slide-split .left { width: 50%; height: 100%; background-size: cover; background-position: center; }'
$html += '.slide-split .right { width: 50%; height: 100%; display: flex; flex-direction: column; justify-content: center; align-items: flex-start; padding: 120px; color: ' + $hashChar + 'ffffff; }'
$html += '.slide-split .right h1 { text-align: left; font-size: 4.8rem; color: ' + $hashChar + 'ffffff; }'
$html += '</style></head><body>'

$imgIdx = 0

foreach ($file in $mdFiles) {
    $fullPath = Join-Path $PSScriptRoot $file
    if (-not (Test-Path $fullPath)) { continue }
    
    $content = Get-Content $fullPath -Raw -Encoding UTF8
    
    $blocks = $content -split '(?m)\n\n'
    
    foreach ($block in $blocks) {
        $block = $block.Trim()
        if ([string]::IsNullOrWhiteSpace($block)) { continue }
        if ($block -match '^```') { continue }

        if ($block -match $h1Regex) {
            $title = $matches[1]
            $bg = $images[$imgIdx % $images.Length]
            $imgIdx++
            $html += ('<div class="slide slide-split"><div class="left" style="background-image: url(''{0}'');"></div><div class="right"><h1>{1}</h1></div></div>' -f $bg, $title)
        }
        elseif ($block -match $h2Regex) {
            $title = $matches[1]
            $html += ('<div class="slide slide-q"><h1>{0}</h1></div>' -f $title)
        }
        elseif ($block -match $h3Regex) {
            $title = $matches[1]
            $bg = $images[$imgIdx % $images.Length]
            $imgIdx++
            $html += ('<div class="slide slide-a" style="background-image: url(''{0}'');"><h1>{1}</h1></div>' -f $bg, $title)
        }
        elseif ($block -match '^[\*\-]\s') {
            $html += '<div class="slide slide-standard"><div class="card text-left">'
            $lines = $block -split '`n'
            $html += '<ul>'
            foreach ($line in $lines) {
                if ($line -match '^[\*\-]\s*(.*)') {
                    $html += ('<li>{0}</li>' -f $matches[1])
                } elseif ($line -match '^[0-9]+\.\s*(.*)') {
                    $html += ('<li>{0}</li>' -f $matches[1])
                }
            }
            $html += '</ul></div></div>'
        }
        else {
            $period = [char]12290
            $sentences = $block.Split($period)
            $groupedText = ''
            $count = 0
            
            foreach ($sentence in $sentences) {
                $s = $sentence.Trim()
                if ([string]::IsNullOrWhiteSpace($s)) { continue }
                $s += [char]12290
                
                $s = $s -replace '\*\*(.*?)\*\*', '<span style="color: #2563eb;">$1</span>'
                
                $groupedText += ('<p>{0}</p>' -f $s)
                $count++
                
                if ($count -ge 2) {
                    $html += ('<div class="slide slide-standard"><div class="card">{0}</div></div>' -f $groupedText)
                    $groupedText = ''
                    $count = 0
                }
            }
            if ($count -gt 0) {
                $html += ('<div class="slide slide-standard"><div class="card">{0}</div></div>' -f $groupedText)
            }
        }
    }
}

$html += '</body></html>'
[System.IO.File]::WriteAllText($outHtml, $html, [System.Text.Encoding]::UTF8)

Write-Host 'HTML generated. Printing to PDF using Edge...'
$edgePath = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$htmlUrl = 'file:///' + $outHtml.Replace('\', '/')

Start-Process -FilePath $edgePath -ArgumentList '--headless','--disable-gpu',`"--print-to-pdf=`"$outPdf`"`",`"`"$htmlUrl`"`" -Wait -PassThru

if (Test-Path $outPdf) {
    Write-Host 'Successfully generated Umada PDF at ' $outPdf
} else {
    Write-Host 'Failed to generate PDF.'
}
