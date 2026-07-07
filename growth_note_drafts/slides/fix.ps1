$text = [System.IO.File]::ReadAllText("generate_massive_slides.ps1")
$text = $text.Replace("`r", "").Replace("`n", "`r`n")
[System.IO.File]::WriteAllText("generate_massive_slides_crlf.ps1", $text, [System.Text.Encoding]::UTF8)
