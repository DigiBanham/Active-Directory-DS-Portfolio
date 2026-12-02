# Active Directory & Windows Infrastructure Homelab

A hands-on Windows infrastructure project built in Oracle VirtualBox to practice deploying, configuring, administering, and troubleshooting a small Active Directory domain environment.

<p align="left">
  <img src="https://img.shields.io/badge/Windows_Server-2025-0078D4?style=flat-square&logo=windows&logoColor=white" alt="Windows Server 2025">
  <img src="https://img.shields.io/badge/Windows_11-Enterprise-0078D4?style=flat-square&logo=windows&logoColor=white" alt="Windows 11 Enterprise">
  <img src="https://img.shields.io/badge/Active_Directory-AD_DS-2563EB?style=flat-square&logo=microsoft&logoColor=white" alt="Active Directory Domain Services">
  <img src="https://img.shields.io/badge/PowerShell-Administration-5391FE?style=flat-square&logo=powershell&logoColor=white" alt="PowerShell">
  <img src="https://img.shields.io/badge/Oracle_VirtualBox-Virtualization-183A61?style=flat-square&logo=virtualbox&logoColor=white" alt="Oracle VirtualBox">
</p>

## Project at a glance

| Metric | Lab result |
|---|---:|
| Virtual machines | 2 |
| Active Directory forest/domain | 1 |
| Domain controller | 1 (`DC1`) |
| Domain-joined Windows client | 1 (`CLIENT1`) |
| DHCP scope | 1 internal IPv4 scope |
| User accounts verified in `_USERS` at provisioning validation | 1,000 |
| Documented implementation modules | 9 |
| Troubleshooting case study files | 4 |

## Explore the project

### 📘 Implementation documentation

1. 🖥️ [Environment and network configuration](Documentation/01-Environment-and-Server-Configuration.md)
2. 🏢 [Active Directory deployment](Documentation/02-Active-Directory-Deployment.md)
3. 🌐 [Routing and Remote Access (RRAS/NAT)](Documentation/03-Routing-and-Remote-Access.md)
4. 📡 [DHCP Server configuration](Documentation/04-DHCP-Server-Configuration.md)
5. 👥 [Identity and account administration](Documentation/05-Identity-and-Account-Administration.md)
6. 💻 [Network services and client integration](Documentation/06-Network-Services-and-Client-Integration.md)
7. 🔐 [ADUC Administration and Resource Permissions](Documentation/07-ADUC-Administration-and-Resource-Permissions.md)
8. 🛡️ [Account Security and Authentication Troubleshooting](Documentation/08-Account-Security-and-Authentication-Troubleshooting.md)
9. 🔑 [Delegated Administration and RSAT](Documentation/09-Delegated-Administration-and-RSAT.md)

### ⚙️ PowerShell administration and automation

- [PowerShell scripts and learning roadmap](PowerShell/README.md) — documented command-line exercises, a domain controller health report (standalone validation pending), and deferred automation plans.
- [Bulk user provisioning exercise](Documentation/05-Identity-and-Account-Administration.md#bulk-account-provisioning-using-powershell) — third-party script execution and verification of 1,000 user objects.

### 🧰 Troubleshooting case studies

- 🔎 [DNS registration on a multihomed domain controller](Troubleshooting/01-Multihomed-DNS-Registration.md)
- 🌐 [DNS forwarder reachability and cleanup](Troubleshooting/02-DNS-Forwarder-Reachability.md)
- ⏱️ [Domain controller health and Windows Time](Troubleshooting/03-Domain-Controller-Health-and-Time.md)
- 🔐 [Account security and authentication support cases](Troubleshooting/04-Account-Security-and-Authentication.md) — simulated incidents and a GPMC rendering issue.

### 📂 Evidence and references

- 🖼️ [Screenshot index](Screenshots/README.md)
- 📚 [Microsoft and technical references](References/README.md)

## Overview

The lab simulates a small Windows domain environment with a Windows Server 2025 domain controller and a Windows 11 Enterprise client. DC1 provides Active Directory Domain Services (AD DS), DNS, DHCP, routing/NAT, and domain time services for the isolated internal network.

The project covers both implementation and operational troubleshooting. Work includes deploying a new forest, configuring DNS on a multihomed domain controller, provisioning directory accounts, applying password policies, integrating a Windows client, validating core services, and practicing delegated administration and help desk authentication support.

## Network architecture

![Current lab network topology](Architecture/Network-Topology.png)

The internal network uses `172.16.0.0/24`. DC1's internal interface is statically configured as `172.16.0.1`; CLIENT1 receives its network configuration from the DHCP scope. The External interface on DC1 connects to VirtualBox NAT for outbound connectivity.

## Environment

| Component | Configuration |
|---|---|
| Virtualization | Oracle VirtualBox |
| Domain controller | `DC1` — Windows Server 2025 Datacenter Evaluation, Desktop Experience |
| Client | `CLIENT1` — Windows 11 Enterprise Evaluation |
| Domain FQDN | `juancloudsolutions.com` |
| NetBIOS domain | `JUANCLOUDSOLUTI` |
| DC1 External NIC | VirtualBox NAT; DHCP-assigned address |
| DC1 Internal NIC | VirtualBox Internal Network; `172.16.0.1/24`; no default gateway |
| DHCP scope | `172.16.0.100`–`172.16.0.200` |
| Client gateway / DNS | `172.16.0.1` |

## Implementation highlights

- Deployed two virtual machines and configured a dual-homed Windows Server domain controller.
- Installed AD DS and DNS, created the `juancloudsolutions.com` forest, and promoted DC1 to a domain controller.
- Configured the DNS zone and controlled DNS registration so that the internal domain publishes DC1's intended internal address.
- Installed and configured DHCP and Routing and Remote Access (RRAS/NAT) to provide automatic client addressing and outbound connectivity.
- Joined CLIENT1 to the domain and verified domain access and network configuration.
- Created and managed organizational units, users, and security groups; performed account lifecycle operations.
- Used an attributed third-party PowerShell script for bulk account provisioning and verified 1,000 user objects in the `_USERS` OU.
- Configured and applied Active Directory password policies, including Fine-Grained Password Policies.
- Configured the domain account lockout policy and verified lockout, account disabling, and logon-hour restrictions from CLIENT1.
- Practiced help desk account recovery, password resets with a forced password-change prompt, and domain account diagnostics using ADUC and `net user`.
- Delegated HR password reset permissions to a dedicated Help Desk security group and used RSAT on CLIENT1 for remote directory administration.
- Verified OU-scoped and task-specific authorization through an allowed HR password reset, a denied IT password reset, and denied HR account disabling.
- Verified that the Help Desk account was denied interactive sign-in to DC1 while retaining delegated remote administration capabilities.
- Configured DC1 to synchronize with external NIST NTP peers and verified Windows Time health.

## Troubleshooting highlights

| Scenario | Investigation and outcome |
|---|---|
| Multihomed DNS registration | Identified unwanted records from DC1's External interface, disabled its DNS registration, restricted DNS listening to the Internal IPv4 address, and verified the authoritative host record. |
| DNS forwarder reachability | Tested both forwarders over UDP and TCP; removed an unreachable IPv6 forwarder and retained the working IPv4 forwarder. |
| Domain controller time | Identified that DC1 was using its local clock, configured external NTP peers on the forest-root PDC Emulator, and verified successful synchronization. |
| Domain controller health | Used `dcdiag`, service checks, and share verification to assess AD DS, DNS, SYSVOL, and Netlogon availability. |
| Simulated authentication incidents | Verified account lockout and recovery, disabled-account and logon-hour denials, and the forced password-change prompt. |
| GPMC report rendering (lab issue) | Restored report visibility using a lab-specific Trusted Sites workaround; security-zone changes require review. |

## Tools and technologies

**🪟 Windows infrastructure:** Windows Server 2025, Windows 11 Enterprise, AD DS, DNS Server, DHCP Server, RRAS/NAT, Windows Time.

**⚙️ Administration and troubleshooting:** PowerShell, Active Directory Users and Computers, Group Policy Management Console, Server Manager, Remote Server Administration Tools (RSAT), `net user`, `dcdiag`, `Resolve-DnsName`, `nslookup`, and `w32tm`.

**💻 Virtualization and documentation:** Oracle VirtualBox, Git, GitHub, Markdown.

## Scope and design notes

- This is a self-directed virtual lab, not a production deployment.
- The environment uses one domain controller and one Windows client; multi-domain-controller replication is outside the current scope.
- The AD DS forest was deployed through Server Manager and the AD DS Configuration Wizard. The PowerShell script generated by the wizard was reviewed as a learning reference, not executed to perform the promotion.
- The bulk-provisioning exercise uses a third-party script credited in the identity administration documentation.
- The [PowerShell directory](PowerShell/README.md) contains an AI-assisted, read-only health report adapted from documented checks. Standalone execution is pending; advanced scripting is deferred while the lab focuses on administration and support.
- The separate Windows Server Core learning track is maintained outside this portfolio snapshot.

## 🧭 Current learning and planned extensions

I am currently developing practical Tier 1 support and Windows administration skills, building on the deployed domain and the completed account administration and delegation exercises.

**Currently learning / in progress:**

- **ADUC and identity administration:** build on completed account management and delegated administration exercises with account expiration testing, computer account management, and additional delegated permission validation (user creation and group membership restrictions, forced password changes, and end-user sign-in verification).
- **Authentication diagnostics:** investigate account lockouts and password resets using Security events, practice native AD PowerShell diagnostics, and verify resultant fine-grained password policies. Explore Microsoft Account Lockout and Management Tools after native diagnostics (optional).
- **Group Policy:** create and link GPOs, validate policy application, and troubleshoot inheritance and scope.
- **File services and permissions:** complete the intended AGDLP resource permission assignment, configure shared folders, and verify effective access with authorized and unauthorized accounts.
- **Ticketing systems and Tier 1 troubleshooting:** currently learning ticket intake, prioritization, endpoint troubleshooting, escalation, resolution documentation, and end-user verification using simulated support scenarios involving CLIENT1 and the existing domain.

**Planned — advanced projects:** more advanced [PowerShell automation](PowerShell/README.md#deferred-automation-plans), a separate Server Core AD DS deployment, additional domain controllers, and hybrid identity exploration with Microsoft Entra ID.

The current learning topics describe active study and practice; individual exercises are not verified implementations unless documented with supporting evidence. Advanced projects remain planned. PowerShell continues to support routine administration, troubleshooting, and verification during the current phase.
