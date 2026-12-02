# ADUC Administration and Resource Permissions

## Overview

Building upon the existing Active Directory infrastructure, this lab focuses on departmental directory organization, user account administration, authentication restrictions, security group management, and group-based resource permissions.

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

To explore scalable resource access management, I implemented the group-nesting portion of the AGDLP model:

**Accounts → Global Groups → Domain Local Groups → Permissions**

I created a Domain Local security group named `Project 1 Staff` and nested the `Recruiters` Global security group within it.

![Nesting a global group within a domain local group](../Screenshots/Desktop-Experience/User-and-Group-Management/12-Adding-Global-Group-to-Local-Group.png)

*Figure 6. Adding the Recruiters Global security group to the Project 1 Staff Domain Local security group.*

### Intended Permission Architecture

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

### NTFS Permission Configuration

I created a folder named `Project 1` on DC1 and examined how Active Directory security groups can be assigned NTFS permissions through the folder's Security properties.

The initial permission configuration demonstrates a direct assignment to the `Recruiters` security group, including Read & Execute, List Folder Contents, and Read permissions.

![Configuring group-based NTFS permissions](../Screenshots/Desktop-Experience/User-and-Group-Management/14-Modifying-Group-File-Permissions.png)

*Figure 7. Configuring read-related NTFS permissions for the Recruiters security group.*

To complete the intended AGDLP implementation, the resource permissions should be assigned to `Project 1 Staff` rather than directly to `Recruiters`.

## 6. Outcome

This lab expanded the existing Active Directory environment to incorporate departmental organization, account restrictions, privileged group administration, security group nesting, and group-based NTFS permissions.

| Administrative Task | Result |
|---|---|
| Departmental OU creation | HR OU created |
| Manual account provisioning | New departmental user created |
| Directory reorganization | More than 20 users relocated |
| Account restrictions | Logon hours and workstation settings configured |
| Built-in group administration | Backup Operators membership exercised |
| Departmental security group | Recruiters Global security group created |
| Resource access group | Project 1 Staff Domain Local security group created |
| Group nesting | AGDLP group structure configured |
| NTFS permissions | Direct security group assignment demonstrated |

The next validation step is to complete the resource permission assignment through the Domain Local group and verify effective access using authorized and unauthorized test accounts.

## References

- [Andy Malone MVP — Active Directory Users & Groups Made Easy](https://www.youtube.com/watch?v=5MBo8vXY1rk)
- [Microsoft Learn — Manage User Accounts in Windows Server](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage-user-accounts-in-windows-server)
- [Microsoft Learn — Active Directory Security Groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups)
- [Microsoft Learn — Privileged Accounts and Groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/security-best-practices/appendix-b--privileged-accounts-and-groups-in-active-directory)
