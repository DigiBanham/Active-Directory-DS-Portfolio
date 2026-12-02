# References

The following official Microsoft resources informed the configuration and troubleshooting work documented in this portfolio.

## Active Directory Domain Services

- [Install Active Directory Domain Services](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-)
- [Active Directory Domain Services functional levels](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/active-directory-functional-levels)
- [What's new in Windows Server 2025](https://learn.microsoft.com/en-us/windows-server/get-started/whats-new-windows-server-2025)
- [Active Directory default user accounts](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-default-user-accounts)

## DNS and domain controller configuration

- [Best practices for DNS client settings](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/best-practices-for-dns-client-settings)
- [Avoid registering unwanted network adapters in DNS on multihomed domain controllers](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/unwanted-nic-registered-dns-mulithomed-dc)
- [Verify DNS functionality to support directory replication](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/troubleshoot/verify-dns-functionality-to-support-directory-replication)
- [DNS troubleshooting guidance](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-dns-guidance)
- [Troubleshooting DNS servers](https://learn.microsoft.com/en-us/windows-server/networking/dns/troubleshoot/troubleshoot-dns-server)

## Account security and authentication

See the [account security lab references](../Documentation/08-Account-Security-and-Authentication-Troubleshooting.md#references) for Microsoft documentation on lockout policies, fine-grained password policies, directory attributes, and `net user`, as well as the exercise references.

## Delegated administration and RSAT

See the [delegated administration lab references](../Documentation/09-Delegated-Administration-and-RSAT.md#references) for Microsoft documentation on the Delegation of Control Wizard, OU-based administration, RSAT, and interactive logon rights.

## PowerShell references

- [Install-ADDSForest](https://learn.microsoft.com/en-us/powershell/module/addsdeployment/install-addsforest?view=windowsserver2025-ps)
- [Set-DnsClient](https://learn.microsoft.com/en-us/powershell/module/dnsclient/set-dnsclient?view=windowsserver2025-ps)
- [Remove-DnsServerResourceRecord](https://learn.microsoft.com/en-us/powershell/module/dnsserver/remove-dnsserverresourcerecord?view=windowsserver2025-ps)

> References are provided for further study. Configuration values in the lab are specific to this virtual environment and should not be copied into a production network without design review.
