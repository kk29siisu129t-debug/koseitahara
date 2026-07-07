$ErrorActionPreference = 'Stop'

$chapters = @(
    @{ md = "01_domain_slides.md"; pptx = "01_domain_presentation.pptx"; pdf = "01_domain_presentation.pdf"; imgFilter = "chapter1_domain_moat_*.png" },
    @{ md = "02_launch_slides.md"; pptx = "02_launch_presentation.pptx"; pdf = "02_launch_presentation.pdf"; imgFilter = "chapter2_launch_team_*.png" },
    @{ md = "03_scale_slides.md"; pptx = "03_scale_presentation.pptx"; pdf = "03_scale_presentation.pdf"; imgFilter = "chapter3_scale_system_*.png" }
)

$imgDir = "C:\Users\kk29s\.gemini\antigravity\brain\56320616-d522-49e9-8c3f-26215015b7a6"

$ppt = New-Object -ComObject PowerPoint.Application
$ppt.Visible = [Microsoft.Office.Core.MsoTriState]::msoTrue

foreach ($chap in $chapters) {
    $mdPath = Join-Path $PSScriptRoot $chap.md
    $outPptx = Join-Path $PSScriptRoot $chap.pptx
    $outPdf = Join-Path $PSScriptRoot $chap.pdf
    $imgFile = Get-ChildItem -Path $imgDir -Filter $chap.imgFilter | Select-Object -First 1

    $presentation = $ppt.Presentations.Add()
    $presentation.PageSetup.SlideSize = 7 # ppSlideSizeOnScreen16x9

    $content = Get-Content $mdPath -Raw -Encoding UTF8
    if ($content -match "(?s)^---.*?---(.*)") {
        $content = $matches[1]
    }
    $slidesText = $content -split "(?m)^---$"

    foreach ($text in $slidesText) {
        $slideText = $text.Trim()
        if ([string]::IsNullOrWhiteSpace($slideText)) { continue }
        
        $slideText = $slideText -replace "^#+\s*", ""
        $slideText = $slideText -replace "(?m)^#+\s*", ""
        $slideText = $slideText -replace "\*\*", ""

        $slide = $presentation.Slides.Add($presentation.Slides.Count + 1, 12) # ppLayoutBlank
        $slide.FollowMasterBackground = [Microsoft.Office.Core.MsoTriState]::msoFalse
        $slide.Background.Fill.ForeColor.RGB = 1644825

        if ($presentation.Slides.Count -eq 1 -and $imgFile) {
            $shape = $slide.Shapes.AddPicture($imgFile.FullName, [Microsoft.Office.Core.MsoTriState]::msoFalse, [Microsoft.Office.Core.MsoTriState]::msoTrue, 0, 0, 960, 540)
            $overlay = $slide.Shapes.AddShape(1, 0, 0, 960, 540)
            $overlay.Fill.ForeColor.RGB = 0
            $overlay.Fill.Transparency = 0.6
            $overlay.Line.Visible = [Microsoft.Office.Core.MsoTriState]::msoFalse
        }

        $textBox = $slide.Shapes.AddTextbox(1, 50, 100, 860, 340)
        $textBox.TextFrame.TextRange.Text = $slideText
        $textBox.TextFrame.TextRange.Font.Name = "Meiryo"
        $textBox.TextFrame.TextRange.Font.Size = 44
        $textBox.TextFrame.TextRange.Font.Color.RGB = 16777215
        $textBox.TextFrame.TextRange.ParagraphFormat.Alignment = 2
        $textBox.TextFrame.VerticalAnchor = 3
    }

    if (Test-Path $outPptx) { Remove-Item $outPptx -Force }
    $presentation.SaveAs($outPptx)

    if (Test-Path $outPdf) { Remove-Item $outPdf -Force }
    $presentation.SaveAs($outPdf, 32)
}
$ppt.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($ppt) | Out-Null
Write-Host "Done PPT All Chapters"
