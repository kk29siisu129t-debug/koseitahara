@echo off
powershell.exe -Command "$text = [IO.File]::ReadAllText('generate_massive_slides.ps1'); $text = $text -replace \"`n\", \"`r`n\" -replace \"`r`r`n\", \"`r`n\"; [IO.File]::WriteAllText('generate_massive_slides_crlf.ps1', $text, [System.Text.Encoding]::UTF8)"
