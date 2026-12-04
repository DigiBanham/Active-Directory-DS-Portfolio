# Troubleshooting: Domain Controller Health and Time Dependency

## Initial health assessment

A verbose `dcdiag /v` run after the AD DS and DNS deployment identified Windows Time Event ID 36. DC1 was using the Local CMOS Clock and had not synchronized with an external time provider. DC1 is the only domain controller and holds all five FSMO roles, including the forest-root PDC Emulator.

## Why time synchronization matters

Kerberos authentication uses timestamps; significant clock skew can cause authentication failures. The forest-root PDC Emulator sits at the top of the Active Directory time hierarchy in this lab. DC1 was configured with two external NIST peers and subsequently reported Stratum 2 synchronization and a passing DCDIAG Windows Time check. The detailed commands, connectivity tests, peer configuration and results are in the [Windows Time case study](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Troubleshooting/03-Domain-Controller-Health-and-Time.md).

## Supporting domain controller checks

- `Get-Service -Name NTDS,DNS,Netlogon,DFSR` showed core services running.
- `net share` showed `SYSVOL` and `NETLOGON` present.
- A subsequent DCDIAG result showed the Windows Time check passing.

## Outcome

The documented checks established core directory service and share availability and corrected the initial time synchronization finding. This does not establish multi-DC replication health; the lab contains one domain controller.

## Evidence

- [Initial DCDIAG findings](../Screenshots/Desktop-Experience/Active-Directory/Domain-Controller-Health-and-Time/19-dcdiag-errors.png)
- [DCDIAG Windows Time check passed](../Screenshots/Desktop-Experience/Active-Directory/Domain-Controller-Health-and-Time/23-DCDIAG-W32Time-Passed.png)
- [Core AD DS services](../Screenshots/Desktop-Experience/Active-Directory/Domain-Controller-Health-and-Time/30a-Important-Services-for-ADDS.png)
- [SYSVOL and NETLOGON shares](../Screenshots/Desktop-Experience/Active-Directory/Domain-Controller-Health-and-Time/30b-Important-Shares-for-ADDS.png)
