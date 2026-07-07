$ErrorActionPreference = 'Stop'
$edgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
$outPdf = Join-Path $PSScriptRoot "Master_Growth_Strategy_Slides_Umada.pdf"
$htmlUrl = "file:///" + (Join-Path $PSScriptRoot "umada_presentation.html").Replace("\", "/")

Start-Process -FilePath $edgePath -ArgumentList "--headless","--disable-gpu","--print-to-pdf=`"$outPdf`"","`"$htmlUrl`"" -Wait -PassThru

if (Test-Path $outPdf) {
    Write-Host "Successfully generated Umada PDF at $outPdf"
} else {
    Write-Host "Failed to generate PDF."
}
