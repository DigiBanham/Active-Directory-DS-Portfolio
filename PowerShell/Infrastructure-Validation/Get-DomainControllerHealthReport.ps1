#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Displays core domain controller health and Windows Time information.
.DESCRIPTION
    Read-only adaptation of the checks documented in the lab. Run locally on
    DC1 in elevated Windows PowerShell. Standalone execution is pending lab
    validation. Review all output manually; this is not a pass/fail test.
.EXAMPLE
    .\Get-DomainControllerHealthReport.ps1
#>

$computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
if ($computer.DomainRole -notin 4, 5) {
    throw 'Run this report on a domain controller.'
}

Write-Host "Domain controller: $($computer.Name)"

Write-Host "`n=== Core services ==="
Get-Service -Name NTDS, DNS, Netlogon, DFSR, W32Time |
    Format-Table Name, Status -AutoSize

Write-Host "`n=== Shared resources (look for SYSVOL and NETLOGON) ==="
net.exe share
if ($LASTEXITCODE -ne 0) { Write-Warning 'net share reported an error.' }

Write-Host "`n=== Domain controller diagnostics ==="
dcdiag.exe /v
if ($LASTEXITCODE -ne 0) { Write-Warning 'dcdiag returned a nonzero exit code.' }

Write-Host "`n=== Windows Time source ==="
w32tm.exe /query /source
if ($LASTEXITCODE -ne 0) { Write-Warning 'Windows Time source query failed.' }

Write-Host "`n=== Windows Time status ==="
w32tm.exe /query /status
if ($LASTEXITCODE -ne 0) { Write-Warning 'Windows Time status query failed.' }

Write-Host "`nReview all diagnostic output, service states and share availability manually."
