# PowerShell Administration and Automation

This directory extends the Active Directory and Windows infrastructure homelab with reusable PowerShell tools for identity administration and infrastructure validation. The initial scripts are AI-assisted adaptations of commands used in the lab documentation. They are read-only and are ready for review and standalone testing; the individual commands and the packaged scripts are distinct validation milestones.

## Available scripts

| Script | Purpose | Status |
|---|---|---|
| [Get-ADUserInventory.ps1](Identity-and-Account-Management/Get-ADUserInventory.ps1) | Discover an OU, count its user objects and inspect a sample of account attributes, including UPN and enabled status. | Commands verified; standalone test pending |
| [Get-DomainControllerHealthReport.ps1](Infrastructure-Validation/Get-DomainControllerHealthReport.ps1) | Display core AD DS services, shares, domain controller diagnostics and Windows Time status. | Based on documented checks; standalone test pending |

## Usage

Run the following examples from the repository root in Windows PowerShell on DC1. Copy the reviewed script to the lab if the repository is on a different computer. The Active Directory module and appropriate read permissions are required for the inventory script; run the health report on the domain controller in an elevated session.

```powershell
.\PowerShell\Identity-and-Account-Management\Get-ADUserInventory.ps1
.\PowerShell\Infrastructure-Validation\Get-DomainControllerHealthReport.ps1
```

The inventory script defaults to `_USERS` and a 10-account sample. It stops if there is no matching OU or if the name matches more than one OU. The health report displays diagnostic output for manual interpretation; it does not automatically certify that the domain controller is healthy.

## Completed PowerShell lab exercises

- [Bulk account provisioning and account verification](../Documentation/05-Identity-and-Account-Administration.md#bulk-account-provisioning-using-powershell): I used Josh Madakor's [AD_PS](https://github.com/joshmadakor1/AD_PS/tree/master) script and verified 1,000 user objects. The original script is linked rather than redistributed; it contains a shared lab password.
- [AD DS deployment and verification](../Documentation/02-Active-Directory-Deployment.md): forest, domain, DNS and domain controller checks. The wizard-generated deployment script was reviewed, not executed.
- [DNS troubleshooting](../Troubleshooting/01-Multihomed-DNS-Registration.md) and [forwarder troubleshooting](../Troubleshooting/02-DNS-Forwarder-Reachability.md).
- [Domain controller health and time synchronization](../Troubleshooting/03-Domain-Controller-Health-and-Time.md).
- [RRAS configuration](../Documentation/03-Routing-and-Remote-Access.md) and [DHCP configuration](../Documentation/04-DHCP-Server-Configuration.md): service, network and scope verification commands.

## Planned scripting exercises

| Planned script | Learning objective |
|---|---|
| `Set-BulkUserUPN.ps1` | Identify users with missing UPNs, preview changes with `-WhatIf`, test one account and verify results before bulk modification. |
| `New-BulkADUsers.ps1` | Build an original provisioning workflow with secure password input, input validation, explicit account attributes and error handling. |
| `Test-DNSConfiguration.ps1` | Consolidate DNS registration, listening interface, forwarding and resolution checks. |
| `Test-DHCPConfiguration.ps1` | Inspect DHCP service status, scope options, interface bindings and leases. |
| `Join-Domain.ps1` | Practice PowerShell-based workstation domain integration and verification. |
| Server Core deployment scripts | Automate server configuration and AD DS deployment in the separate Server Core learning track. |

These are planned exercises, not completed or published scripts.

## Design considerations

- Prefer readable scripts, descriptive variable names, dynamic environment discovery and narrowly scoped operations.
- Keep credentials out of source code and review scripts before executing them.
- Validate read-only scripts against the existing manual results before adding new automation.
- Use a test account and preview changes when developing modifying scripts. Do not execute lab-specific automation in production without review.

See the [main project README](../README.md) for architecture and the complete documentation index.
