# PowerShell Administration and Automation

This directory contains PowerShell resources for Active Directory administration in the shared Windows homelab. The current priority is hands-on ADUC administration, Group Policy, file permissions, endpoint troubleshooting, and ticketing practice. PowerShell remains a tool for routine administration and verification; advanced automation is deferred until there are practical administrative tasks to automate.

## Available scripts

| Script | Purpose | Status |
|---|---|---|
| [Get-DomainControllerHealthReport.ps1](Infrastructure-Validation/Get-DomainControllerHealthReport.ps1) | Consolidate core AD DS service, share, domain controller diagnostic, and Windows Time checks for troubleshooting. | AI-assisted adaptation of documented checks; standalone lab validation pending |
| [Get-ADUserInventory.ps1](Identity-and-Account-Management/Get-ADUserInventory.ps1) | Count users in a named OU and display a sample of account attributes. | Read-only adaptation of documented commands; standalone lab validation pending |

## Usage

Run from the repository root in an elevated Windows PowerShell session on DC1. Copy the reviewed script to the lab if the repository is on a different computer.

```powershell
.\PowerShell\Infrastructure-Validation\Get-DomainControllerHealthReport.ps1
```

The health report displays read-only diagnostic output for manual interpretation; it does not automatically certify that the domain controller is healthy. The manual user inventory and verification commands remain in the [identity administration documentation](../Documentation/05-Identity-and-Account-Administration.md#outcome-and-account-verification); the existing inventory script is a read-only adaptation awaiting standalone validation.

## Completed PowerShell lab exercises

- [Bulk account provisioning and account verification](../Documentation/05-Identity-and-Account-Administration.md#bulk-account-provisioning-using-powershell): I used Josh Madakor's [AD_PS](https://github.com/joshmadakor1/AD_PS/tree/master) script and verified 1,000 user objects. The original [1_CREATE_USERS.ps1](https://github.com/joshmadakor1/AD_PS/blob/master/1_CREATE_USERS.ps1) is linked rather than redistributed; it contains a shared lab password and the source repository has no explicit license.
- [AD DS deployment and verification](../Documentation/02-Active-Directory-Deployment.md): forest, domain, DNS and domain controller checks. The wizard-generated deployment script was reviewed, not executed.
- [DNS troubleshooting](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Troubleshooting/01-Multihomed-DNS-Registration.md) and [forwarder troubleshooting](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Troubleshooting/02-DNS-Forwarder-Reachability.md).
- [Domain controller health and time synchronization](../Troubleshooting/03-Domain-Controller-Health-and-Time.md).
- [RRAS configuration](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Documentation/03-Routing-and-Remote-Access.md) and [DHCP configuration](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Documentation/04-DHCP-Server-Configuration.md): service, network and scope verification commands.
- [Domain account diagnostics](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#command-line-diagnostics): retrieved account and password information using `net user aburtt /domain` from PowerShell.

## Deferred automation plans

These exercises are reserved for a later phase, after further hands-on administration and ticketing practice. The goal is to automate meaningful, recurring administrative tasks rather than package simple one-off queries into scripts.

| Planned script or exercise | Practical objective |
|---|---|
| `Set-BulkUserUPN.ps1` | Remediate missing UPNs in a scoped OU, preview changes with `-WhatIf`, test one account, and verify bulk results. |
| `Get-ADUserInventoryReport.ps1` | Build an actionable identity audit with account status, missing attributes, potential inactivity, password-expiration settings, and CSV reporting. |
| `New-BulkADUsers.ps1` | Develop an original CSV-based onboarding workflow with secure password input, explicit account attributes, duplicate detection, and execution reporting. |
| `Get-DomainControllerHealthReport.ps1` improvements | Validate the existing script and add structured or timestamped reporting and meaningful diagnostic warnings. |
| `Get-InactiveADUsers.ps1` | Identify potentially inactive accounts for administrative review, not automatic disabling. |
| `Join-Domain.ps1` | Develop a workstation provisioning workflow that includes prerequisites, OU placement, domain integration, and verification. |
| Server Core deployment scripts | Automate server configuration and AD DS deployment in the separate Server Core learning track. |

No new scripts for these deferred exercises are included. The existing health report and user inventory script are available for later validation and refinement.

## Design considerations

- Prefer readable scripts, descriptive variable names, dynamic environment discovery and narrowly scoped operations.
- Keep credentials out of source code and review scripts before executing them.
- Validate read-only scripts against the existing manual results before adding new automation.
- Use a test account and preview changes when developing modifying scripts. Do not execute lab-specific automation in production without review.

Network service automation plans are maintained in the [infrastructure PowerShell index](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/PowerShell/README.md). See the [main project README](../README.md) for the directory documentation index.
