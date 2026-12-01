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
[ADUC Administration and Resource Permissions](07-ADUC-Administration-and-Resource-Permissions.md).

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

This confirms the current OU population, rather than the number of accounts added by a single execution. The populated directory supports subsequent account lifecycle, group membership, and password policy exercises. I also used a domain user account to validate authentication on CLIENT1, as documented in [Network Services and Client Integration](06-Network-Services-and-Client-Integration.md).

## Password policy administration

Fine-Grained Password Policies were configured using Password Settings Objects (PSOs). The lab work included creating policy objects, configuring password and account lockout settings, assigning policies to appropriate users or security groups, and checking policy application.

The supplied screenshot set does not contain dedicated PSO configuration captures. The work is included as a completed lab exercise based on the project information provided, but policy-specific screenshots or sanitized PowerShell output should be added as supporting evidence in a later update.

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
