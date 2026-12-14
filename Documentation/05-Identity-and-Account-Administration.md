# Identity and Account Administration

## Overview

This part of the lab focuses on common Active Directory administration tasks: organizing directory objects, managing user and group membership, provisioning test accounts, and applying password policies.

## Organizational units and administrative account

I created a dedicated `_ADMINS` Organizational Unit to separate administrative accounts from standard user objects. A separate administrative account with the `a-` naming prefix was created and added to the `Domain Admins` security group.

The account was used to validate domain sign-in using both the UPN and NetBIOS domain formats. The `Domain Admins` membership is used only for the isolated lab; broad privileged group membership should be minimized in production environments.

Evidence:

- [Administrative OU](../Screenshots/Desktop-Experience/Active-Directory/Identity-and-Account-Administration/14-Adding-OUs.png)
- [User created in the administrative OU](../Screenshots/Desktop-Experience/Active-Directory/Identity-and-Account-Administration/15-Adding-User-To-OU.png)
- [Account creation options](../Screenshots/Desktop-Experience/Active-Directory/Identity-and-Account-Administration/16-New-User-Password-Options.png)
- [Domain Admins membership](../Screenshots/Desktop-Experience/Active-Directory/Identity-and-Account-Administration/17-Adding-User-To-Group.png)
- [Domain administrator sign-in](../Screenshots/Desktop-Experience/Active-Directory/Identity-and-Account-Administration/18-Domain-Administrator-Sign-In.png)

## User, OU, and group administration

The lab exercises included:

- Creating and organizing Organizational Units.
- Creating and modifying domain user accounts.
- Creating security groups and managing their membership.
- Adding users to and removing users from security groups.
- Practicing account lifecycle tasks, including disabling and deleting test accounts.
- Verifying group membership and account placement in the directory.

For additional hands-on administration exercises covering
departmental organization, account restrictions, security
group nesting, and group-based NTFS permissions, see
[ADUC and Security Group Administration](07-ADUC-Administration-and-Resource-Permissions.md).

## Bulk account provisioning using PowerShell

### Purpose and approach

To simulate a larger enterprise directory, I used a PowerShell script to bulk-provision test user accounts rather than creating each account manually through Active Directory Users and Computers (ADUC). The populated directory provides a foundation for practicing security group membership, account lifecycle management, and password policy administration at scale.

I downloaded and extracted the [AD_PS project by Josh Madakor](https://github.com/joshmadakor1/AD_PS/tree/master) and used its `1_CREATE_USERS.ps1` script with the accompanying `names.txt` input file. The script is a third-party learning resource; the implementation and testing were performed in my lab.

### Script preparation and execution environment

I launched Windows PowerShell ISE 5.1 as an administrator and opened `1_CREATE_USERS.ps1` using the file browser.

![Opening the bulk user creation script in PowerShell ISE](../Screenshots/Desktop-Experience/Active-Directory/Bulk-User-Provisioning/01-Opening-ADDSCreateUsers-PS1-Script.png)

*Figure 1. Opening the downloaded account-provisioning script in an elevated PowerShell ISE session.*

The script requires the Active Directory PowerShell module, sufficient directory permissions to create users, and access to the `names.txt` file.

PowerShell's execution policy initially restricted script execution. For this isolated lab, I ran the following command and accepted the confirmation prompt:

```powershell
Set-ExecutionPolicy Unrestricted
```

Without an explicit scope, this command changes the `LocalMachine` execution policy, rather than only the current session. Execution policy helps prevent unintended script execution; it is not a security boundary. For future runs, a reviewed script and a more restrictive, session-scoped policy such as `RemoteSigned` are preferable to a machine-wide `Unrestricted` policy. Group Policy settings may take precedence. See [Microsoft's execution policy documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1).

Because `Get-Content .\names.txt` uses a relative path, PowerShell's current working directory must contain `names.txt`. I navigated to the extracted script directory using `cd`. The equivalent command below uses `$HOME` to avoid hardcoding the administrative account's profile name:

```powershell
cd "$HOME\Desktop\AD_PS-master\AD_PS-master"
```

### Script logic

The following selected excerpts explain the original script's functionality. The shared lab password is omitted from the documentation.

#### 1. Input data and password preparation

```powershell
$USER_FIRST_LAST_LIST = Get-Content .\names.txt
$password = ConvertTo-SecureString $PASSWORD_FOR_USERS -AsPlainText -Force
```

- `Get-Content` reads the names from `names.txt`, with each line representing a user to provision.
- `$PASSWORD_FOR_USERS` stores the shared test-account password in the original script.
- `ConvertTo-SecureString` converts the plaintext value into the `SecureString` format required by `New-ADUser -AccountPassword`.

The password conversion occurs once before the loop. It does not protect a plaintext password stored in the script itself. Shared passwords are used here only for isolated lab testing; a future improvement would be to prompt for the password with `Read-Host -AsSecureString` instead of embedding it in the source.

#### 2. Organizational Unit creation

```powershell
New-ADOrganizationalUnit -Name _USERS -ProtectedFromAccidentalDeletion $false
```

The command attempts to create a dedicated `_USERS` OU at the domain root to keep the generated accounts separate from other directory objects. Accidental deletion protection is disabled by the script to facilitate lab cleanup. In a production environment, this protection would generally remain enabled.

#### 3. Name parsing and username construction

```powershell
foreach ($n in $USER_FIRST_LAST_LIST) {
    $first = $n.Split(" ")[0].ToLower()
    $last = $n.Split(" ")[1].ToLower()
    $username = "$($first.Substring(0,1))$($last)".ToLower()
    Write-Host "Creating user: $($username)" -BackgroundColor Black -ForegroundColor Cyan
    # User creation command follows here.
}
```

The `foreach` loop processes each line of the input file. `Split(" ")` separates a first and last name, and `ToLower()` normalizes the values to lowercase. `Substring(0,1)` extracts the first initial, which is combined with the surname to generate the account name.

For example, an input of `Alex Smith` produces `asmith`. `Write-Host` displays the account name being processed in the console. The message indicates a creation attempt, not confirmation that the account was created successfully.

#### 4. Active Directory account creation

The `New-ADUser` cmdlet runs inside the loop, using the values generated for the current input line.

| Parameter | Purpose |
|---|---|
| `-AccountPassword` | Supplies the converted test password. |
| `-GivenName`, `-Surname` | Populate the user's first and last name attributes. |
| `-DisplayName`, `-Name` | Set the display name and directory object name to the generated username. |
| `-EmployeeID` | Uses the generated username as a lab employee identifier. |
| `-PasswordNeverExpires $true` | Prevents password expiration for the generated test accounts. |
| `-Path` | Uses ADSI to retrieve the domain distinguished name and targets the `_USERS` OU. |
| `-Enabled $true` | Requests that the new account be enabled. |

In this lab, the intended destination is `OU=_USERS,DC=juancloudsolutions,DC=com`. The script does not explicitly set `SamAccountName` or `UserPrincipalName`; those sign-in attributes should be inspected during validation. A more robust provisioning workflow would explicitly configure sign-in attributes, validate the input, handle duplicate usernames, and track successful and failed creations. See [New-ADUser](https://learn.microsoft.com/en-us/powershell/module/activedirectory/new-aduser?view=windowsserver2025-ps) for the cmdlet reference.

### Script execution and troubleshooting

After navigating to the extracted directory, I executed the script from the PowerShell ISE console.

```powershell
.\1_CREATE_USERS.ps1
```

During execution, `New-ADOrganizationalUnit` returned an error because an OU named `_USERS` already existed. The error was non-terminating, so the script continued to process the names and attempt account creation in the existing OU. There was no need to delete or recreate the OU simply to proceed with provisioning.

![Bulk provisioning script execution and existing OU error](../Screenshots/Desktop-Experience/Active-Directory/Bulk-User-Provisioning/02-Executing-CreateUsers-Script.png)

*Figure 2. PowerShell ISE output showing the existing-OU error and subsequent account creation attempts. Sensitive values are redacted.*

An improvement for repeatable execution would be to check whether the OU exists before attempting to create it and to handle directory errors explicitly.

### Outcome and account verification

After the script executed, I queried Active Directory to retrieve the distinguished name of the `_USERS` OU, count the user objects within it, and inspect a sample of the provisioned accounts. I used `Select-Object -ExpandProperty` to retrieve the OU's distinguished name as a string rather than manually constructing the directory path.

```powershell
$ouPath = Get-ADOrganizationalUnit -Filter "Name -eq '_USERS'" |
    Select-Object -ExpandProperty DistinguishedName

# Count the users currently in the OU
Get-ADUser -Filter * -SearchBase $ouPath |
    Measure-Object

# Inspect a sample of user accounts
Get-ADUser -Filter * -SearchBase $ouPath |
    Select-Object -First 10 Name, SamAccountName, UserPrincipalName, Enabled
```

The query returned a count of **1,000 user accounts** in `_USERS`. The displayed sample accounts had populated `Name` and `SamAccountName` attributes and were enabled. Their `UserPrincipalName` attributes were empty, consistent with the original script not explicitly assigning UPNs. Bulk remediation of missing UPNs is deferred to the [future PowerShell automation exercises](../PowerShell/README.md#deferred-automation-plans).

![PowerShell verification of the 1,000 user accounts in the _USERS OU](../Screenshots/Desktop-Experience/Active-Directory/Bulk-User-Provisioning/02a-Confirming-User-Creation.png)

*Figure 3. PowerShell output confirming 1,000 user objects in the `_USERS` OU and displaying a sample of account attributes.*

This confirms the current OU population, rather than the number of accounts added by a single execution. The populated directory supports subsequent account lifecycle, group membership, and password policy exercises. I also used a domain user account to validate authentication on CLIENT1, as documented in [Client Domain Integration](06-Network-Services-and-Client-Integration.md).

## Password policy administration

The Default Domain Policy sets one password and lockout policy for every account in the domain. Fine-grained password policies (FGPPs) allow different requirements for specific users or groups, such as stricter rules for administrative accounts, without changing the domain-wide baseline.

An FGPP is stored as a Password Settings Object (PSO) in the domain's Password Settings Container. A PSO is not delivered through Group Policy, so it cannot be linked to an OU; it [applies to user objects and global security groups](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/fine-grained-password-policies). Each PSO contains a complete set of password and lockout values, and only one PSO is effective for a user; settings from multiple PSOs are never merged. Microsoft documents how the [resultant PSO](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2008-R2-and-2008/cc754544(v=ws.10)) is selected:

1. PSOs linked directly to the user take priority over PSOs that apply through the user's global security groups.
2. Among the PSOs being compared, the lowest **Precedence** value wins. If two share the lowest value, the PSO with the smallest GUID is used, so distinct precedence values are recommended.
3. If no PSO applies, the Default Domain Policy settings remain in effect.

### PSO for IT administrators

I created `PSO-IT-Admins` in Active Directory Administrative Center (ADAC) and applied it to the `JCS-IT-Admins` security group. I set the precedence to `10` rather than `1` to leave room for higher-priority policies later.

| Setting | Value |
|---|---|
| Precedence | 10 |
| Minimum password length | 12 characters |
| Password history | 24 passwords remembered |
| Complexity requirements | Enabled |
| Reversible encryption | Disabled |
| Minimum / maximum password age | 1 day / 42 days |
| Lockout threshold | 6 failed attempts |
| Reset failed attempts counter after | 30 minutes |
| Lockout duration | 30 minutes |
| Applies to | `JCS-IT-Admins` |
| Protected from accidental deletion | Enabled |

The main difference from the Windows Server default domain password settings is the 12-character minimum length, compared with the default of 7. For members of this group, the PSO's lockout values also replace the domain lockout policy. The domain threshold, originally 5 attempts in [Account Security and Authentication Troubleshooting](08-Account-Security-and-Authentication-Troubleshooting.md), was later raised to 10, so the PSO's 6-attempt threshold is stricter for IT administrators.

![ADAC Create Password Settings dialog for PSO-IT-Admins with precedence 10, 12-character minimum length, lockout settings and JCS-IT-Admins in Directly Applies To](../Screenshots/Desktop-Experience/User-and-Group-Management/32a-FGPP-Object-ITAdmins.png)

*Figure 4. `PSO-IT-Admins` configuration in ADAC.*

### Verification

I confirmed the PSO's settings and then checked which policy actually applies to a member of `JCS-IT-Admins`:

```powershell
Get-ADFineGrainedPasswordPolicy -Filter *
Get-ADUserResultantPasswordPolicy -Identity Zvarian
```

`Get-ADFineGrainedPasswordPolicy` returned `PSO-IT-Admins` with the configured values and `AppliesTo` set to `CN=JCS-IT-Admins,OU=IT`. `Get-ADUserResultantPasswordPolicy` returned the same PSO for the test user, confirming that the 12-character minimum and the PSO lockout settings are the effective policy for that account.

![PowerShell output of Get-ADFineGrainedPasswordPolicy and Get-ADUserResultantPasswordPolicy showing PSO-IT-Admins as the resultant policy for a JCS-IT-Admins member](../Screenshots/Desktop-Experience/User-and-Group-Management/32b-Confirming-FGPP.png)

*Figure 5. PSO details and the resultant password policy for a group member.*

For domain account lockout configuration, client-side validation, and account recovery, see [Account Security and Authentication Troubleshooting](08-Account-Security-and-Authentication-Troubleshooting.md).

## Administrative command examples

```powershell
# Inspect the groups associated with a user
Get-ADPrincipalGroupMembership -Identity "<admin-account>" |
    Select-Object Name

# List domain organizational units
Get-ADOrganizationalUnit -Filter * |
    Select-Object Name,DistinguishedName

# List enabled and disabled user accounts
Get-ADUser -Filter * -Properties Enabled |
    Select-Object Name,SamAccountName,Enabled
```

These are reference commands for inspecting directory objects. Review identity scope and permissions before running administrative commands in any environment.

## Skills demonstrated

- Active Directory object organization and administration.
- User and security-group lifecycle management.
- Administrative account separation and privileged group awareness.
- PowerShell-assisted bulk provisioning.
- Fine-Grained Password Policy administration.
- Basic validation of directory objects and group membership.
