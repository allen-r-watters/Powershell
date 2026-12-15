<#
.SYNOPSIS
    Generates Detect-Meraki8021x.ps1 from Remediate-Meraki8021x.ps1 so both halves of the
    Intune Remediation share one code base. Run after every change to the remediation script.
    Both files are written as ASCII with CRLF line endings and no BOM.
#>
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'Remediate-Meraki8021x.ps1'
$dst = Join-Path $PSScriptRoot 'Detect-Meraki8021x.ps1'

$text = [IO.File]::ReadAllText($src)
if ($text -match '[^\x00-\x7F]') { throw 'Remediate-Meraki8021x.ps1 contains non-ASCII characters; Windows PowerShell 5.1 may misread them.' }
$text = ($text -replace "`r`n", "`n") -replace "`n", "`r`n"

$pattern = "[string]`$Mode = 'Remediate'"
$count = ([regex]::Matches($text, [regex]::Escape($pattern))).Count
if ($count -ne 1) { throw "Expected exactly one '$pattern' in the source script, found $count." }

$ascii = New-Object System.Text.ASCIIEncoding
[IO.File]::WriteAllText($src, $text, $ascii)
[IO.File]::WriteAllText($dst, $text.Replace($pattern, "[string]`$Mode = 'Detect'"), $ascii)
Write-Host "Wrote $dst"
