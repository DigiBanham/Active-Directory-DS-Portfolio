# Move existing AD screenshots and update Markdown references. Run from repository root.
# Default: preview only. Use -Apply to perform changes.
[CmdletBinding()]
param([switch]$Apply)

$ErrorActionPreference = 'Stop'
$repo = (Get-Location).Path
$base = Join-Path $repo 'Screenshots/Desktop-Experience/Active-Directory'
if (-not (Test-Path -LiteralPath $base -PathType Container)) { throw 'Run this script from the repository root.' }

$mapping = [ordered]@{
    '01-ADDS-Install1.png' = 'ADDS-Deployment'
    '02-ADDS-Install2.png' = 'ADDS-Deployment'
    '03-New-Forest-Configuration.png' = 'ADDS-Deployment'
    '04-Domain-Controller-Options.png' = 'ADDS-Deployment'
    '05-DNS-Delegation-Warning.png' = 'ADDS-Deployment'
    '06-PS-Script-Install-ADDS.png' = 'ADDS-Deployment'
    '07-ADDS-Promotion-Completed.png' = 'ADDS-Deployment'
    '08-Forest-and-Domain-Verification.png' = 'ADDS-Deployment'
    '09-Domain-Controller-Verification.png' = 'ADDS-Deployment'
    '10-DNS-SRV-Record-Initial-Verification.png' = 'DNS-Configuration-and-Troubleshooting'
    '11-Associating-IP-Addresses-To-NAdapter.png' = 'DNS-Configuration-and-Troubleshooting'
    '12-DNS-Listening-Interfaces.png' = 'DNS-Configuration-and-Troubleshooting'
    '13-DNS-Output-Discrepancy.png' = 'DNS-Configuration-and-Troubleshooting'
    '14-Adding-OUs.png' = 'Identity-and-Account-Administration'
    '15-Adding-User-To-OU.png' = 'Identity-and-Account-Administration'
    '16-New-User-Password-Options.png' = 'Identity-and-Account-Administration'
    '17-Adding-User-To-Group.png' = 'Identity-and-Account-Administration'
    '18-Domain-Administrator-Sign-In.png' = 'Identity-and-Account-Administration'
    '19-dcdiag-errors.png' = 'Domain-Controller-Health-and-Time'
    '20-Initial-Windows-Time-Configuration.png' = 'Domain-Controller-Health-and-Time'
    '20-Initial-Windows-Time-Configuration1.png' = 'Domain-Controller-Health-and-Time'
    '20-Initial-Windows-Time-Configuration2.png' = 'Domain-Controller-Health-and-Time'
    '21-External-NTP-Connectivity-Test.png' = 'Domain-Controller-Health-and-Time'
    '22-Windows-Time-Synchronization-Verification.png' = 'Domain-Controller-Health-and-Time'
    '22-Windows-Time-Synchronization-Verification1.png' = 'Domain-Controller-Health-and-Time'
    '22-Windows-Time-Synchronization-Verification2.png' = 'Domain-Controller-Health-and-Time'
    '23-DCDIAG-W32Time-Passed.png' = 'Domain-Controller-Health-and-Time'
    '24-DNS-Client-Configuration-Verification.png' = 'DNS-Configuration-and-Troubleshooting'
    '25a-IPv4-Forwarder-Reachability-Tests.png' = 'DNS-Configuration-and-Troubleshooting'
    '25b-IPv4-Forwarder-Reachability-Tests.png' = 'DNS-Configuration-and-Troubleshooting'
    '25c-IPv6-Forwarder-Reachability-Failures.png' = 'DNS-Configuration-and-Troubleshooting'
    '25d-IPv6-Forwarder-Reachability-Failures.png' = 'DNS-Configuration-and-Troubleshooting'
    '26-Removing-Unreachable-DNS-Forwarder.png' = 'DNS-Configuration-and-Troubleshooting'
    '27-Final-DNS-Forwarder-Configuration.png' = 'DNS-Configuration-and-Troubleshooting'
    '28-Exernal-DNS-Resolution-Verification.png' = 'DNS-Configuration-and-Troubleshooting'
    '29a-Final-DCDIAG-DNS-Results.png' = 'DNS-Configuration-and-Troubleshooting'
    '29b-Final-DCDIAG-DNS-Results.png' = 'DNS-Configuration-and-Troubleshooting'
    '30a-Important-Services-for-ADDS.png' = 'Domain-Controller-Health-and-Time'
    '30b-Important-Shares-for-ADDS.png' = 'Domain-Controller-Health-and-Time'
}

# Validate destinations before making changes.
foreach ($name in $mapping.Keys) {
    $source = Join-Path $base $name
    $destination = Join-Path (Join-Path $base $mapping[$name]) $name
    if ((Test-Path -LiteralPath $source) -and (Test-Path -LiteralPath $destination)) {
        throw "Both source and destination exist: $name. Resolve the duplicate before continuing."
    }
    if (-not (Test-Path -LiteralPath $source) -and -not (Test-Path -LiteralPath $destination)) {
        Write-Warning "Screenshot not found: $name"
    }
}

# Prepare Markdown updates, keeping unrelated text and line endings intact.
$updates = @()
Get-ChildItem -LiteralPath $repo -Recurse -File -Filter '*.md' | ForEach-Object {
    $path = $_.FullName
    $original = [System.IO.File]::ReadAllText($path)
    $revised = $original
    foreach ($name in $mapping.Keys) {
        $revised = $revised.Replace("Active-Directory/$name", "Active-Directory/$($mapping[$name])/$name")
    }
    if ($original -cne $revised) {
        $updates += [PSCustomObject]@{ Path = $path; Content = $revised }
    }
}

foreach ($name in $mapping.Keys) {
    $source = Join-Path $base $name
    $folder = Join-Path $base $mapping[$name]
    $destination = Join-Path $folder $name
    if (Test-Path -LiteralPath $source) {
        Write-Host "Move: $name -> $($mapping[$name])/$name"
        if ($Apply) {
            New-Item -ItemType Directory -Path $folder -Force | Out-Null
            Move-Item -LiteralPath $source -Destination $destination
        }
    }
}

foreach ($update in $updates) {
    Write-Host "Update Markdown: $($update.Path)"
    if ($Apply) {
        [System.IO.File]::WriteAllText($update.Path, $update.Content, [System.Text.UTF8Encoding]::new($false))
    }
}

if (-not $Apply) { Write-Host "Preview only. Run again with -Apply to make changes." }
else { Write-Host "Migration finished. Review git status and git diff before committing." }
