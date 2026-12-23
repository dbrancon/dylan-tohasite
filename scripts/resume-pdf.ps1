# Prints the live /resume/ page to static/files/dylan_resume.pdf with Edge.
# Workflow: edit the data files, push, wait for Netlify to deploy, run this, then commit and push the PDF.
param([string]$Url = "https://dylanbrancon.com/resume/")

$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$out = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\static\files\dylan_resume.pdf"))
$profileDir = Join-Path $env:TEMP "resume-pdf-edge"

Start-Process -FilePath $edge -Wait -ArgumentList @(
    "--headless", "--disable-gpu", "--no-pdf-header-footer",
    "--user-data-dir=`"$profileDir`"", "--print-to-pdf=`"$out`"", "$Url`?v=$(Get-Random)"
)

$pdf = [IO.File]::ReadAllText($out, [Text.Encoding]::GetEncoding(28591))
$pages = [regex]::Matches($pdf, '/Type\s*/Page[^s]').Count
if ($pages -ne 1) { throw "Resume is $pages pages, expected 1: shorten resumeHighlights or the courses." }
"Wrote $out (1 page)"
