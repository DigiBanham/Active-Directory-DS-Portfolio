# Delegated Administration and RSAT

## Overview

This lab simulates onboarding a help desk technician responsible for password recovery for Human Resources (HR) employees. The objective was to delegate a limited administrative responsibility without assigning Domain Admin privileges and to verify the resulting authorization boundary from a domain-joined workstation, including restrictions on direct domain controller sign-in.

**Technologies and tools:** Active Directory Domain Services (AD DS), Active Directory Users and Computers (ADUC), organizational units (OUs), security groups, directory access control lists (ACLs), and Remote Server Administration Tools (RSAT).

## 1. Help Desk Account and Security Group

I created a dedicated `helpdesk` user account and a Global security group named `ITS-Helpdesk` in the `IT` OU. I assigned the account to the security group rather than granting permissions directly to the individual user.

| Directory object | Configuration |
| --- | --- |
| Help Desk account | `helpdesk` |
| Security group | `ITS-Helpdesk` |
| Group scope and type | Global, Security |
| Account and group location | `IT` OU |
| Delegated administrative scope | `HR` OU |

![Global security group properties for ITS-Helpdesk](../Screenshots/Desktop-Experience/User-and-Group-Management/26-Creating-ITS-HelpDesk-Security-Group.png)

*Figure 1. Global security group created for delegated help desk administration.*

![Help Desk account membership in Domain Users and ITS-Helpdesk](../Screenshots/Desktop-Experience/User-and-Group-Management/28a-Adding-Helpdesk-to-Privileged-Security-Group.png)

*Figure 2. Direct group membership of the dedicated Help Desk account.*

Group-based assignment simplifies onboarding, offboarding, and administration of permissions. The location of the technician's account does not determine its administrative scope; the permissions assigned to the security group do.

## 2. Delegation of Control

Using the ADUC Delegation of Control Wizard on the `HR` OU, I assigned `ITS-Helpdesk` the predefined task **Reset user passwords and force password change at next logon**.

I inspected the OU's Advanced Security Settings to verify the resulting access control entries (ACEs). The ACL displayed an explicit Allow entry granting the group Reset password rights over descendant User objects.

![HR OU advanced security settings showing the delegated Reset password permission](../Screenshots/Desktop-Experience/User-and-Group-Management/28b-Confirming-Control-Delegation.png)

*Figure 3. Verification of the password reset permission scoped to descendant user objects in the HR OU.*

This configuration applies the principle of least privilege by assigning a specific administrative task within a defined directory scope, rather than granting broad control of the domain. Inherited permissions remain subject to the target object's effective permissions.

## 3. Remote Administration Using RSAT

I installed the **RSAT: Active Directory Domain Services and Lightweight Directory Services Tools** optional feature on CLIENT1 using an administrative account. CLIENT1 is the Windows hostname; `LabClient3` is its VirtualBox VM name.

![AD DS and AD LDS RSAT optional feature selected on the Windows client](../Screenshots/Desktop-Experience/User-and-Group-Management/29-Installing-RSAT(ADDS)-Into-CLIENT1.png)

*Figure 4. Selection of Active Directory administration tools for installation on the client.*

RSAT provides management tools that allow directory administration from a workstation without requiring an interactive session on the domain controller. Installing RSAT does not grant additional AD DS permissions; the operations available to an account depend on its effective directory rights.

## 4. Delegated Permission Verification

After installing RSAT, I signed in to CLIENT1 with the Help Desk account and opened ADUC. I tested password resets across two OUs, an unrelated administrative operation within HR, and direct interactive sign-in to DC1.

### Authorized Password Reset — HR OU

I initiated a password reset for an HR user from the Help Desk session. ADUC confirmed that the password had been changed.

![Password reset dialog for an HR user with the Help Desk account visible in the Windows Start menu](../Screenshots/Desktop-Experience/User-and-Group-Management/31a-Helpdesk-Account-Can-Reset-HR-Pwds.png)

*Figure 5. Initiating a password reset from the Help Desk workstation session.*

![ADUC confirmation of a successful HR user password reset](../Screenshots/Desktop-Experience/User-and-Group-Management/31b-Helpdesk-Account-Can-Reset-HR-Pwds.png)

*Figure 6. Successful password reset within the delegated HR OU.*

### Unauthorized Password Reset — IT OU

I attempted to reset an IT user's password using the same Help Desk account. ADUC rejected the operation with an **Access is denied** error.

![ADUC access denied error when attempting to reset an IT user password](../Screenshots/Desktop-Experience/User-and-Group-Management/31c-Helpdesk-Account-Cannot-Reset-IT-Pwds.png)

*Figure 7. Password reset denied outside the delegated HR OU.*

### Unauthorized Account Disabling — HR OU

From the Help Desk session, I attempted to disable an HR user account. ADUC rejected the operation due to insufficient access rights. This verifies that the password reset delegation does not extend to disabling the tested user account, even within the delegated OU.

![ADUC insufficient access rights error when disabling an HR user account](../Screenshots/Desktop-Experience/User-and-Group-Management/31d-Helpdesk-Account-Cannot-Disable-Accounts.png)

*Figure 8. Account disabling denied within the delegated HR OU.*

### Restricted Interactive Sign-In — DC1

I attempted to sign in directly to DC1 with the Help Desk account. Windows denied the interactive sign-in attempt, reporting that the sign-in method was not allowed.

![DC1 sign-in screen reporting that the attempted sign-in method is not allowed](../Screenshots/Desktop-Experience/User-and-Group-Management/31e-Helpdesk-Cannot-SignIn-to-DC1.png)

*Figure 9. Interactive sign-in to the domain controller denied.*

Interactive logon rights are separate from directory object permissions. The tested account could administer authorized directory objects remotely through RSAT without being able to sign in interactively to DC1. The specific effective logon-rights policy was not independently inspected.

### Validation Summary

| Validation test | Expected result | Observed result |
| --- | --- | --- |
| Open ADUC remotely | Management console available | Successful |
| Reset an HR user's password | Allowed | Successful |
| Reset an IT user's password | Denied | Access is denied |
| Disable an HR user account | Denied | Insufficient access rights |
| Sign in interactively to DC1 | Denied | Sign-in method not allowed |

The results demonstrate both OU-scoped and task-specific authorization boundaries, together with restricted interactive access to the domain controller. The tests validate the observed operations rather than all possible effective permissions. User creation, group membership changes, and the delegated forced password-change workflow remain unverified.

In a help desk workflow, a password reset should follow approved identity verification procedures. Before closing the ticket, the technician should confirm that the affected user can sign in successfully. This end-user sign-in was not separately verified during this exercise.

For account lockout recovery and password reset troubleshooting, see [Account Security and Authentication Troubleshooting](08-Account-Security-and-Authentication-Troubleshooting.md).

## References

- Microsoft Learn — [Delegation of control in Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/delegation-control-wizard)
- Microsoft Learn — [Delegating administration by using OU objects](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/delegating-administration-by-using-ou-objects)
- Microsoft Learn — [Install and manage Remote Server Administration Tools in Windows](https://learn.microsoft.com/windows-server/administration/install-remote-server-administration-tools)
- Microsoft Learn — [Allow log on locally](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/security-policy-settings/allow-log-on-locally)
