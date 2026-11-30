# Network Services and Client Integration

## Overview

DC1 provides network services to the isolated VirtualBox internal network. DHCP supplies client IPv4 configuration, while Routing and Remote Access (RRAS) with Network Address Translation (NAT) allows the internal client to use DC1's external VirtualBox NAT connection.

## DHCP configuration

The Windows DHCP Server role was deployed and authorized in Active Directory. An IPv4 scope was configured for the internal `172.16.0.0/24` network.

| Scope setting | Configuration |
|---|---|
| Network | `172.16.0.0/24` |
| Subnet mask | `255.255.255.0` |
| Address pool | `172.16.0.100`–`172.16.0.200` |
| Router / default gateway | `172.16.0.1` |
| DNS server | `172.16.0.1` |

The scope provides CLIENT1 with an address on the internal subnet and directs it to DC1 for DNS and gateway services.

## Routing and NAT

RRAS was configured on DC1 to route traffic from the internal virtual network through the External adapter. NAT allows CLIENT1 to use DC1's outbound connection without placing the client directly on the external network.

The two interfaces have separate roles:

- **External:** VirtualBox NAT connection used by DC1 for outbound connectivity.
- **Internal:** Isolated network shared by DC1 and CLIENT1.

## Client domain integration

### Network prerequisites

CLIENT1 uses the VirtualBox Internal Network and receives its IPv4 configuration through DHCP. The client uses DC1 (`172.16.0.1`) for DNS and its default gateway. These settings allow CLIENT1 to locate the domain controller and access domain services. See [DHCP Server Configuration](04-DHCP-Server-Configuration.md) for the network configuration and connectivity validation.

### Joining CLIENT1 to the domain

I joined CLIENT1 to `juancloudsolutions.com` directly from the Windows graphical interface. From **Settings > System > About**, I selected **Domain or workgroup**, then **Change** on the Computer Name tab in System Properties. In the Computer Name/Domain Changes dialog, I selected **Domain** and entered the domain FQDN.

![CLIENT1 configured to join the juancloudsolutions.com domain](../Screenshots/Desktop-Experience/Active-Directory/Client-Domain-Integration/03b-Joining-CLIENT1-to-Domain.png)

*Figure 1. Specifying the Active Directory domain in the Computer Name/Domain Changes dialog on CLIENT1.*

I completed the domain join using an authorized domain account. The client-side GUI workflow provides hands-on practice with a common desktop support task and connects the workstation to the domain's centralized identity and authentication services.

### Domain sign-in verification

After joining the domain, I used the **Other user** option at the Windows sign-in screen to authenticate with a domain user account. The sign-in screen identified `JUANCLOUDSOLUTI` as the domain.

![CLIENT1 domain sign-in screen](../Screenshots/Desktop-Experience/Active-Directory/Client-Domain-Integration/04-Joined-CLIENT1-to-Domain-Verification.png)

*Figure 2. CLIENT1 sign-in screen showing the NetBIOS domain name.*

After signing in, I opened **Settings > Accounts** and confirmed that the active Windows session displayed a domain-qualified user account. This validated domain-user authentication from the client, rather than only verifying the existence of a directory object on DC1.

![Windows Accounts settings showing a signed-in domain user](../Screenshots/Desktop-Experience/Active-Directory/Client-Domain-Integration/04a-Joined-CLIENT1-to-Domain-Verification.png)

*Figure 3. Windows Accounts settings confirming a domain-user session on CLIENT1.*

The domain account provisioning and PowerShell verification are documented in [Identity and Account Administration](05-Identity-and-Account-Administration.md).

## Validation commands

The following commands are useful when inspecting client configuration and domain connectivity:

```powershell
# Inspect assigned addresses, DNS, and gateway
ipconfig /all

# Inspect domain membership
(Get-CimInstance Win32_ComputerSystem).Domain

# Query the domain controller's DNS record through DC1
Resolve-DnsName "dc1.juancloudsolutions.com" -Server 172.16.0.1

# Inspect the active domain logon server
$env:LOGONSERVER
```

These are additional diagnostic commands for inspecting the client. For DHCP lease and routing verification, see [DHCP Server Configuration](04-DHCP-Server-Configuration.md) and [Routing and Remote Access](03-Routing-and-Remote-Access.md).

## Result

CLIENT1 was joined to the Active Directory domain through the Windows GUI, and domain-user authentication was validated. DC1 supplies DHCP, DNS, and routed outbound access for the isolated internal network.
