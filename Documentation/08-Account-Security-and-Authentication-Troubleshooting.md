# Account Security and Authentication Troubleshooting

## Overview

This lab focused on securing Active Directory Domain Services (AD DS) accounts, enforcing authentication restrictions, and troubleshooting common user sign-in issues. I configured security controls on DC1 and tested their effects from CLIENT1 to evaluate both the administrative and end-user experience.

**Technologies and tools:** Windows Server 2025, Windows 11, Group Policy Management Console (GPMC), Active Directory Users and Computers (ADUC), and PowerShell.

## Domain Account Lockout Policy

I modified the Default Domain Policy for `juancloudsolutions.com` to mitigate repeated password-guessing attempts. The policy was configured in Group Policy Management Editor under:

`Computer Configuration > Policies > Windows Settings > Security Settings > Account Policies > Account Lockout Policy`

| Policy | Configured value |
| --- | --- |
| Account lockout threshold | 5 invalid logon attempts |
| Account lockout duration | 10 minutes |
| Reset account lockout counter after | 10 minutes |
| Allow Administrator account lockout | Enabled |

![Configured domain account lockout policy](../Screenshots/Desktop-Experience/User-and-Group-Management/16c-New-Lockout-Policy.png)

*Figure 1. Configured account lockout settings in the Default Domain Policy.*

The policy establishes domain-wide defaults unless an applicable fine-grained password policy overrides them. The threshold limits repeated authentication attempts, but overly restrictive settings can increase support incidents and enable intentional account lockouts. Password length and complexity are complementary controls; they were not modified during this exercise.

### Account Lockout and Recovery

I submitted five incorrect passwords for the test account `aburtt` on CLIENT1. Windows denied authentication and displayed an account lockout notification.

![Windows sign-in denied because the domain account is locked](../Screenshots/Desktop-Experience/User-and-Group-Management/17-Testing-Account-Lockout-on-CLIENT1.png)

*Figure 2. Client-side confirmation of account lockout.*

I located the account in ADUC and selected **Unlock account** under its Account properties. A subsequent sign-in restored access to the client desktop.

![ADUC account properties showing the unlock account option](../Screenshots/Desktop-Experience/User-and-Group-Management/18a-Unlocking-User-Account-After-Lockout.png)

*Figure 3. Manual account recovery through ADUC.*

Recurring lockouts warrant further investigation into stored credentials, disconnected sessions, services, or other sources of failed authentication before repeatedly unlocking the account.

## Account Lifecycle and Access Restrictions

### Account Disabling

To simulate employee offboarding, I disabled the test account in ADUC and verified that CLIENT1 rejected a subsequent sign-in attempt. Disabling an account prevents new domain authentication without deleting the directory object. Re-enablement should require authorization; production offboarding also requires handling existing sessions and access to other services.

![Windows sign-in denied because the account is disabled](../Screenshots/Desktop-Experience/User-and-Group-Management/19b-Account-Termination-Confirmation.png)

*Figure 4. Authentication denied after disabling the domain account.*

### Logon Hours

I configured the test account to deny logon throughout Tuesday and verified that CLIENT1 displayed a time-restriction error during the prohibited period.

![ADUC logon hours configured to deny Tuesday sign-ins](../Screenshots/Desktop-Experience/User-and-Group-Management/20a-Applying-Logon-Hours.png)

*Figure 5. Account-level logon schedule.*

![Windows sign-in denied due to account time restrictions](../Screenshots/Desktop-Experience/User-and-Group-Management/20b-Confirming-Logon-Hours-Restriction-.png)

*Figure 6. Client-side verification of the logon restriction.*

Logon schedules can support maintenance windows and organizational access requirements. They do not automatically terminate existing interactive sessions. Exceptions should follow the organization's authorization process.

## Help Desk Authentication Troubleshooting

I simulated a support ticket involving a user unable to sign in. Using the domain search function in ADUC, I located the affected account and inspected its properties rather than assuming a password reset was necessary.

| Diagnostic check | Support consideration |
| --- | --- |
| Account status | Determine whether the account is disabled or locked. |
| Account expiration | Verify whether access has expired; extend only with authorization. |
| Password status | Check password age, expiration, and applicable policy exceptions. |
| Logon hours | Determine whether the attempted sign-in falls within permitted hours. |
| Logon workstations | Review computer-specific account restrictions. |

![ADUC account properties used to investigate authentication issues](../Screenshots/Desktop-Experience/User-and-Group-Management/22b-Login-Issues-Troubleshooting.png)

*Figure 7. Account properties used to differentiate potential authentication failures.*

I enabled **Advanced Features** in ADUC to inspect directory attributes. `lastLogon` records authentication activity on an individual domain controller, while `lastLogonTimestamp` is replicated but may lag behind recent activity. `pwdLastSet` supports password-age investigations when evaluated alongside the effective password policy and account flags. The account initially had **Password never expires** enabled, so password age alone was insufficient to establish expiration.

### Password Reset

I reset the test account's password in ADUC and required a password change at the next logon. CLIENT1 displayed the expected password-change prompt, confirming enforcement of that requirement.

![Windows prompt requiring a password change before sign-in](../Screenshots/Desktop-Experience/User-and-Group-Management/23c-Password-Reset-Confirmation.png)

*Figure 8. Client-side confirmation of the forced password-change requirement.*

In a support environment, identity verification must precede account recovery. Temporary passwords should be unique, policy-compliant, and communicated through an approved secure channel. Access restoration should be confirmed before closing the ticket.

### Command-Line Diagnostics

I executed the Windows `net user` command from PowerShell to retrieve domain account information:

```powershell
net user aburtt /domain
```

The output provided account status, password dates, permitted logon hours, workstation restrictions, and group membership information. These details help distinguish password expiration from other authentication restrictions. At the time of this query, the account was active, had a scheduled password expiration date, and allowed logon at all hours. This reflects a later account state than the earlier restriction tests.

![Domain account information returned by net user in PowerShell](../Screenshots/Desktop-Experience/User-and-Group-Management/24-Powershell-User-Account-Information.png)

*Figure 9. Command-line inspection of domain account and password status.*

For remote support scenarios involving VPN or Outlook, the proposed diagnostic approach is to verify identity, establish whether the problem affects one or multiple services, and determine whether domain connectivity or stale credentials are involved. These application-specific scenarios were not tested in this lab.

## Group Policy Management Report Rendering

- **Issue:** The GPMC Settings tab failed to render the Default Domain Policy report and displayed an `about:security_mmc.exe` error.
- **Resolution:** I added the affected address to the Trusted Sites security zone as a lab-specific workaround.
- **Outcome:** Report visibility was restored without modifying the GPO itself during troubleshooting.

This workaround changes security-zone settings rather than Group Policy content. In a managed environment, changes to security-zone trust require review and authorization.

## Related documentation

- [Identity and Account Administration](05-Identity-and-Account-Administration.md#password-policy-administration) — fine-grained password policy exercises.
- [ADUC Administration and Resource Permissions](07-ADUC-Administration-and-Resource-Permissions.md#2-user-account-management-and-restrictions) — earlier account restriction exercises.
- [Authentication troubleshooting case summary](../Troubleshooting/04-Account-Security-and-Authentication.md) — simulated support incidents and the GPMC rendering issue.

- [Delegated Administration and RSAT](09-Delegated-Administration-and-RSAT.md) — least-privilege password recovery and validation of administrative access restrictions.

## References

- Microsoft Learn — [Account Lockout Policy](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/security-policy-settings/account-lockout-policy)
- Microsoft Learn — [Account lockout threshold](https://learn.microsoft.com/windows/security/threat-protection/security-policy-settings/account-lockout-threshold)
- Microsoft Learn — [Fine-grained password policies](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/adac/fine-grained-password-policies)
- Microsoft Learn — [Active Directory Accounts](https://learn.microsoft.com/windows/security/identity-protection/access-control/active-directory-accounts)
- Microsoft Learn — [Active Directory attributes](https://learn.microsoft.com/en-us/windows/win32/ad/attributes) and [lastLogonTimestamp](https://learn.microsoft.com/windows/win32/adschema/a-lastlogontimestamp)
- Microsoft Learn — [net user](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/net-user)
- Kevtech IT Support — *IT: Active Directory Home Labs (Password Hardening, Locked outs, Login Hours, Unlock Accounts,)* and *IT: Helpdesk Level 1 Dealing With Account Lock Out/Password Reset (Tips and Tricks)* (lab exercise references).
