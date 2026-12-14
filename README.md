# Active Directory Domain Services Portfolio

A hands-on Windows Server 2025 lab demonstrating directory deployment, identity administration, authentication troubleshooting and least-privilege delegated administration. The underlying virtualization and network services are documented separately in the [Windows Server Infrastructure Lab](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab). Both repositories use the same two-VM environment; they are not separate deployments.

## Project at a glance

| Metric | Lab result |
|---|---:|
| Virtual machines (shared environment) | 2 |
| AD forest/domain | 1 |
| Domain controller | 1 (`DC1`) |
| Domain-joined Windows client | 1 (`CLIENT1`) |
| User accounts verified in `_USERS` at provisioning validation | 1,000 |
| Implementation modules | 6 |
| Troubleshooting case study files | 2 |
| Source screenshots indexed | 78 |

## Explore by technical competency

| Competency | Documentation |
|---|---|
| AD DS deployment and directory health | [Active Directory deployment](Documentation/02-Active-Directory-Deployment.md) |
| Identity, bulk provisioning, password policies | [Identity and account administration](Documentation/05-Identity-and-Account-Administration.md) |
| Domain integration and authentication | [Client domain integration](Documentation/06-Network-Services-and-Client-Integration.md) |
| OUs, security groups, AGDLP group nesting | [ADUC and security group administration](Documentation/07-ADUC-Administration-and-Resource-Permissions.md) |
| Account recovery and policy enforcement | [Account security and authentication troubleshooting](Documentation/08-Account-Security-and-Authentication-Troubleshooting.md) |
| Least-privilege remote administration | [Delegated administration and RSAT](Documentation/09-Delegated-Administration-and-RSAT.md) |
| Diagnostics and case studies | [Domain controller health and time](Troubleshooting/03-Domain-Controller-Health-and-Time.md) · [Authentication support cases](Troubleshooting/04-Account-Security-and-Authentication.md) |
| Command-line administration | [PowerShell scripts and learning roadmap](PowerShell/README.md) |
| Evidence and references | [Screenshot index](Screenshots/README.md) · [Technical references](References/README.md) |

## Implementation highlights

- Deployed AD DS and an AD-integrated DNS zone, created the forest and domain, and promoted DC1 to a domain controller and Global Catalog.
- Verified directory configuration, LDAP service discovery, core services, SYSVOL/NETLOGON shares, and domain-user sign-in from CLIENT1.
- Used an attributed third-party PowerShell script for bulk account provisioning and verified 1,000 user objects in the `_USERS` OU at the time of provisioning.
- Administered OUs, users, security groups, account lockout settings, and authentication restrictions.
- Created a fine-grained password policy (PSO) for the IT administrators group and verified the resultant policy for a group member with PowerShell.
- Configured AGDLP group nesting; resource assignment through the Domain Local group and effective-access verification remain current learning objectives.
- Simulated account recovery and password resets, including verification of the forced password-change prompt.
- Delegated HR password resets through a dedicated Help Desk group and used RSAT to verify allowed resets, denied IT resets and HR account disabling, and denied interactive sign-in to DC1.
- Investigated domain controller health and time synchronization findings; restored GPMC report visibility through a lab-specific workaround.

## Environment

| Component | Configuration |
|---|---|
| Virtualization | Oracle VirtualBox |
| DC1 | Windows Server 2025 Datacenter Evaluation, Desktop Experience |
| CLIENT1 | Windows 11 Enterprise Evaluation (Windows hostname; VirtualBox name `LabClient3`) |
| Domain FQDN / NetBIOS | `juancloudsolutions.com` / `JUANCLOUDSOLUTI` |
| Internal domain DNS | `172.16.0.1` |

See the companion [environment and network topology](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Documentation/01-Environment-and-Server-Configuration.md) for VM resources, addressing, DNS client settings and network design. [DNS registration](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Troubleshooting/01-Multihomed-DNS-Registration.md), [DNS forwarding](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Troubleshooting/02-DNS-Forwarder-Reachability.md), [DHCP](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Documentation/04-DHCP-Server-Configuration.md), [RRAS/NAT](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Documentation/03-Routing-and-Remote-Access.md), and [Windows Time](https://github.com/DigiBanham/Windows-Server-Infrastructure-Lab/blob/main/Troubleshooting/03-Domain-Controller-Health-and-Time.md) are documented there in detail.

## Scope and design notes

- Self-directed virtual lab, not a production deployment; one domain controller, with multi-DC replication outside current scope.
- Forest deployment used the graphical wizard; its generated PowerShell script was reviewed, not executed.
- Bulk provisioning uses an attributed third-party script. The two read-only PowerShell scripts in this repository were drafted with AI assistance, then reviewed and validated in the lab.
- The GPMC Trusted Sites workaround is lab-specific and changes security-zone trust; review is required before production use.
- Original evidence is retained across the two repositories. Original module numbers are retained to avoid unnecessary path changes; gaps indicate extracted material.

## 🧭 Current learning and planned extensions

**Currently learning / in progress:** ADUC account expiration and computer account management; additional delegated permission tests and end-user verification; Security event investigation and native AD PowerShell diagnostics (optional LockoutStatus tool); GPO creation, application, inheritance, scope and troubleshooting; ITSM ticketing and Tier 1 authentication/endpoint troubleshooting. File permissions and effective access are covered in the companion infrastructure learning track.

**Planned — advanced projects:** [advanced PowerShell automation](PowerShell/README.md#deferred-automation-plans), a separate Server Core AD DS deployment, additional domain controllers, and hybrid identity with Microsoft Entra ID. Individual exercises are only complete when supported by documented evidence.
