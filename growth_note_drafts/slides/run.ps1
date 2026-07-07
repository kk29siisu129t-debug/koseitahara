$code = [IO.File]::ReadAllText("generate_massive_slides.ps1")
Invoke-Expression $code
