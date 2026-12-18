# ADUC and Security Group Administration

## Overview

Building upon the existing Active Directory infrastructure, this lab focuses on departmental directory organization, user account administration, authentication restrictions, security group management, and group nesting for resource access.

The exercise simulates common administrative responsibilities performed by IT support technicians and systems administrators in a Windows domain environment.

## 1. Departmental OU and User Administration

I created a dedicated Organizational Unit (OU) named `Human Resources`, later renamed to `HR`, to organize departmental users and security groups.

I manually provisioned a new test user, Robert Malone, configured the account's sign-in attributes, and required a password change at the next logon.

During account creation, I also reviewed the available password and account options. For example, an account can remain disabled until a new employee's scheduled start date.

![New user password and account options](../Screenshots/Desktop-Experience/User-and-Group-Management/03-New-User-Password-Options.png)

*Figure 1. Configuring password and account options during user provisioning.*

### Reorganizing Existing Users

I moved more than 20 previously provisioned user accounts from the `_USERS` OU into the `HR` OU to simulate departmental organization.

ADUC displays a warning when directory objects are moved because their new OU placement may affect applicable Group Policies and inherited administrative permissions.

![Moving existing users into the HR OU](../Screenshots/Desktop-Experience/User-and-Group-Management/09b-Moving-Users.png)

*Figure 2. Relocating existing user accounts into the HR Organizational Unit.*

OU placement establishes administrative organization and policy scope. It does not automatically grant membership in departmental security groups.

## 2. User Account Management and Restrictions

Using ADUC, I explored common account administration operations, including password resets, account disabling, group membership management, and user property configuration.

### Logon Hours

I configured the test user's logon schedule to deny authentication between midnight and 8:00 AM each day.

Logon restrictions can be used to align account access with authorized working hours or organizational security requirements.

![Configuring restricted user logon hours](../Screenshots/Desktop-Experience/User-and-Group-Management/06-Denied-Logon-Hours.png)

*Figure 3. Configuring restricted authentication hours through the user's account properties.*

### Workstation Logon Restrictions

I configured a workstation restriction for `CLIENT1` using the **Log On To** option.

This setting can help restrict an account to designated workstations, such as a computer assigned to a specific employee or department.

![Restricting user authentication to CLIENT1](../Screenshots/Desktop-Experience/User-and-Group-Management/07-Logon-to-Specific-Machines.png)

*Figure 4. Configuring workstation-specific logon restrictions.*

### Account Expiration

I reviewed the account expiration settings available in ADUC.

Expiration dates are particularly useful for temporary employees, contractors, and other time-limited accounts. Once an account expires, domain authentication is restricted without deleting the directory object.

For follow-up exercises verifying account lockouts, logon-hour restrictions, account disabling, and password recovery from CLIENT1, see [Account Security and Authentication Troubleshooting](08-Account-Security-and-Authentication-Troubleshooting.md). For group-based delegation of directory permissions and remote administration, see [Delegated Administration and RSAT](09-Delegated-Administration-and-RSAT.md).

## 3. Built-in Security Groups and Privileged Access

To examine built-in administrative roles, I added the test user to the `Backup Operators` security group.

Members of this group receive privileges that allow them to bypass ordinary file access restrictions when performing authorized backup and restore operations.

This exercise demonstrates how security group membership can grant privileges independently of an account's OU placement.

Because Backup Operators is a privileged group, membership should be restricted to authorized personnel in production environments. The assignment was performed for educational purposes within the isolated lab.

## 4. Departmental Security Group Administration

I created a Global security group named `Recruiters` within the `HR` OU and added selected departmental users to the group.

![Creating the Recruiters global security group](../Screenshots/Desktop-Experience/User-and-Group-Management/10-Creating-Group.png)

*Figure 5. Creating a Global security group for departmental account management.*

### Group Scope and Type

| Group Scope | Typical Application |
|---|---|
| Global | Organizes accounts from the same domain according to department, role, or function. |
| Domain Local | Assigns permissions to resources within the group's own domain. |
| Universal | Consolidates eligible accounts and groups across multiple domains within a forest. |

Security groups are used to assign resource permissions and user rights, while distribution groups are primarily used for email distribution.

The `Recruiters` group represents a departmental role rather than a specific resource permission.

## 5. Group-Based Access Control Using AGDLP

To explore scalable resource access management, I implemented the AGDLP model:

**Accounts → Global Groups → Domain Local Groups → Permissions**

I created a Domain Local security group named `Project 1 Staff` and nested the `Recruiters` Global security group within it.

![Nesting a global group within a domain local group](../Screenshots/Desktop-Experience/User-and-Group-Management/12-Adding-Global-Group-to-Local-Group.png)

*Figure 6. Adding the Recruiters Global security group to the Project 1 Staff Domain Local security group.*

### Permission Architecture

```text
HR User Accounts
        |
        v
Recruiters
(Global Security Group)
        |
        v
Project 1 Staff
(Domain Local Security Group)
        |
        v
NTFS Permissions
(C:\Project 1)
```

| Component | Purpose |
|---|---|
| HR user accounts | Individual employee identities |
| Recruiters | Departmental role membership |
| Project 1 Staff | Resource-specific access group |
| Project 1 folder | Protected Windows file system resource |

This design separates employee role management from resource permission management.

Additional Global security groups representing other departments could be nested within `Project 1 Staff` without assigning permissions to individual employees.

### Resource permission assignment

I created a local folder, `C:\Project 1`, on DC1. I first assigned NTFS permissions directly to the [`Recruiters`](#4-departmental-security-group-administration) Global group, then replaced that entry with the `Project 1 Staff` Domain Local group to complete the AGDLP chain. Members of `Recruiters` receive access through their nested membership in `Project 1 Staff` rather than through a direct permission entry.

### Least-privilege hardening

The folder initially inherited permissions from `C:\`, including an entry that grants the domain `Users` group Read & execute and the ability to create files and folders. Because every domain user belongs to `Users`, a user outside `Recruiters` could still list, read and add content in the folder. The Effective Access tab confirmed this for `jbullins`, a domain user who is not a member of `Recruiters`.

![Effective Access for jbullins before hardening, showing read, list and create rights through the inherited Users entry](../Screenshots/Desktop-Experience/User-and-Group-Management/14f-NonRecruiter-LimitedAccess.png)

*Figure 7. Effective access for a non-member before the inherited `Users` entry was removed. The owner account is redacted.*

To restrict the folder to its intended group, I:

1. Disabled inheritance on `C:\Project 1` and converted the inherited entries into explicit permissions, so the existing SYSTEM and Administrators access was kept.
2. Removed the `Users` and `CREATOR OWNER` entries.
3. Reduced `Project 1 Staff` from Full control to **Modify**. Modify lets project staff read, create, change and delete content, but not change permissions or take ownership, which Full control would allow.

| Principal | Access |
|---|---|
| `Project 1 Staff` | Modify |
| SYSTEM | Full control |
| Administrators | Full control |
| Folder owner (administrative account) | Full control, this folder only |

![Advanced Security Settings for C:\Project 1 showing Project 1 Staff with Modify and no inherited entries](../Screenshots/Desktop-Experience/User-and-Group-Management/14c-Least-Privilege.png)

*Figure 8. Final NTFS permissions with inheritance disabled and `Project 1 Staff` set to Modify. The administrative account is redacted.*

### Effective access verification

I used the Effective Access tab in Advanced Security Settings to evaluate the applied permissions for two accounts. `Recruiters` contains `jdemuth`, `jdonati` and `jdurgin`; `jbullins` is not a member.

| Account | Group membership | Effective access |
|---|---|---|
| `jdemuth` | `Recruiters`, nested in `Project 1 Staff` | Modify-level rights; Full control, Change permissions and Take ownership denied |
| `jbullins` | Not in `Recruiters` | No access |

![Effective Access for jdemuth showing read, write and delete rights, with Full control, Change permissions and Take ownership denied](../Screenshots/Desktop-Experience/User-and-Group-Management/14e-Approved-EffectiveAcess.png)

*Figure 9. Effective access for a `Recruiters` member after hardening.*

![Effective Access for jbullins showing every permission denied](../Screenshots/Desktop-Experience/User-and-Group-Management/14f-NonRecruiter-AccessDenied.png)

*Figure 10. Effective access for a non-member after hardening.*

### Network access test from CLIENT1

Standard domain users cannot sign in interactively to DC1, which is the expected domain controller restriction documented in [Delegated Administration and RSAT](09-Delegated-Administration-and-RSAT.md). To test access as an end user would experience it, I shared the folder from DC1 as `\\DC1\Project 1`, signed in to CLIENT1 as `jbullins` and mapped the share as a network drive. Opening it returned "You do not have permission to access \\DC1\Project 1\", confirming that the NTFS permissions block the non-member over the network.

![CLIENT1 signed in as jbullins with a Windows cannot access \\DC1\Project 1 permission error](../Screenshots/Desktop-Experience/User-and-Group-Management/14h-NTFS-AccessDenied.png)

*Figure 11. Access to the mapped share denied for a non-member on CLIENT1.*

Over the network, Windows applies both share and NTFS permissions, and the more restrictive of the two determines access. The share is hosted on DC1 for this lab; in production, file shares would normally be placed on a member file server rather than a domain controller.

## 6. Outcome

This lab expanded the existing Active Directory environment to incorporate departmental organization, account restrictions, privileged group administration, security groups, and AGDLP-based NTFS permissions.

| Administrative Task | Result |
|---|---|
| Departmental OU creation | HR OU created |
| Manual account provisioning | New departmental user created |
| Directory reorganization | More than 20 users relocated |
| Account restrictions | Logon hours and workstation settings configured |
| Built-in group administration | Backup Operators membership exercised |
| Departmental security group | Recruiters Global security group created |
| Resource access group | Project 1 Staff Domain Local security group created |
| Group nesting | Recruiters nested in Project 1 Staff |
| NTFS permissions | `C:\Project 1` restricted to the Project 1 Staff Domain Local group with Modify |
| Effective access | Member granted Modify-level access; non-member denied locally and over the network |

A further validation step is to open the share from CLIENT1 as a `Recruiters` member and confirm that the share permissions allow Modify-level access over the network.

## References

- [Andy Malone MVP — Active Directory Users & Groups Made Easy](https://www.youtube.com/watch?v=5MBo8vXY1rk)
- [Microsoft Learn — Manage User Accounts in Windows Server](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage-user-accounts-in-windows-server)
- [Microsoft Learn — Active Directory Security Groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups)
- [Microsoft Learn — Privileged Accounts and Groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)
