#Requires -Version 5.1
#Requires -Modules ActiveDirectory
<#
.SYNOPSIS
    Counts Active Directory users in a named OU and displays a sample.
.DESCRIPTION
    Read-only adaptation of the manual inventory commands documented in the lab.
    Standalone execution is pending lab validation. Run in Windows PowerShell
    with the Active Directory module and directory read permissions.
.EXAMPLE
    .\Get-ADUserInventory.ps1 -OUName '_USERS' -SampleSize 10
#>
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$OUName = '_USERS',

    [ValidateRange(1, 10000)]
    [int]$SampleSize = 10
)

# Find exactly one OU; duplicate names could otherwise give ambiguous paths.
$matchingOUs = @(Get-ADOrganizationalUnit -Filter { Name -eq $OUName } -ErrorAction Stop)
if ($matchingOUs.Count -ne 1) {
    throw "Expected one OU named '$OUName'; found $($matchingOUs.Count). Verify the OU name and location."
}

$ouPath = $matchingOUs | Select-Object -ExpandProperty DistinguishedName

# Query the OU and its descendants once, then use the same result for both checks.
$users = @(Get-ADUser -Filter * -SearchBase $ouPath -SearchScope Subtree -ErrorAction Stop)

Write-Host "User inventory: $ouPath"
Write-Host 'Total user objects:'
$users | Measure-Object | Select-Object -ExpandProperty Count

Write-Host "`nSample of up to $SampleSize accounts:"
$users | Select-Object -First $SampleSize Name, SamAccountName, UserPrincipalName, Enabled |
    Format-Table -AutoSize
