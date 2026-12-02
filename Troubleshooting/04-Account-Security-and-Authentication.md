# Troubleshooting: Account Security and Authentication

## Scope

The following cases distinguish intentionally simulated support incidents from a technical issue encountered while administering the lab. The implementation document contains the configurations, diagnostic context, and screenshot evidence.

## Simulated support incidents

| Incident | Investigation and outcome | Evidence and details |
|---|---|---|
| Account lockout | Repeated incorrect passwords triggered a lockout; the test account was unlocked in ADUC and client access was restored. | [Account Lockout and Recovery](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#account-lockout-and-recovery) |
| Disabled account | A simulated offboarding action was followed by a client-side sign-in denial. | [Account Disabling](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#account-disabling) |
| Restricted logon hours | The account schedule denied Tuesday authentication; CLIENT1 displayed a time-restriction error. | [Logon Hours](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#logon-hours) |
| Password reset | ADUC reset the test password and required a change at next logon; the client displayed the expected prompt. Completion of the password change was not independently verified. | [Password Reset](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#password-reset) |

For the diagnostic checks used to distinguish account status, expiration, password status, logon schedules, and workstation restrictions, see [Help Desk Authentication Troubleshooting](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#help-desk-authentication-troubleshooting) and [Command-Line Diagnostics](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#command-line-diagnostics).

For authorization-related access denials, see [Delegated Administration and RSAT](../Documentation/09-Delegated-Administration-and-RSAT.md#4-delegated-permission-verification). Those denials were expected security outcomes during permission testing, not unresolved support incidents.

## Lab issue: GPMC report rendering

The Default Domain Policy Settings report displayed an `about:security_mmc.exe` error. Report visibility was restored using a lab-specific Trusted Sites workaround. The original error was not captured; the subsequent report is visible in the [policy report screenshot](../Screenshots/Desktop-Experience/User-and-Group-Management/16a-Configuring-Lockout-Policy.png).

See [Group Policy Management Report Rendering](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#group-policy-management-report-rendering) for the resolution and security considerations. This is a reported lab workaround, not a general vendor-recommended fix.
