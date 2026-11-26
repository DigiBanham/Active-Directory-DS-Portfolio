# Environment and Server Configuration

## Purpose

I built the lab in Oracle VirtualBox with one Windows Server 2025 domain controller and one Windows 11 Enterprise client. This document describes the virtual infrastructure, addressing plan, and initial server configuration.

## Lab topology

![Current lab network topology](../Architecture/Network-Topology.svg)

*Figure 1. VirtualBox lab network topology.*

### Virtual machines

| System | Operating system | Virtual hardware | Network connections |
|---|---|---|---|
| `DC1` | Windows Server 2025 Datacenter Evaluation | 4 GB RAM, 4 vCPU, 50 GB virtual disk | External: VirtualBox NAT; Internal: VirtualBox Internal Network |
| `CLIENT1` | Windows 11 Enterprise Evaluation | 4 GB RAM, 4 vCPU, 80 GB virtual disk | VirtualBox Internal Network |

![DC1 virtual machine configuration](../Screenshots/Environment-Setup/02-Server-VM-Configuration.png)

*Figure 2. DC1 virtual machine configuration.*

![CLIENT1 virtual machine configuration](../Screenshots/Environment-Setup/03-Client-VM-Configuration.png)

*Figure 3. CLIENT1 virtual machine configuration.*

## Addressing plan

| Interface / service | Configuration |
|---|---|
| DC1 External | DHCP from VirtualBox NAT; address observed during diagnostics was `10.0.2.15` |
| DC1 Internal | Static IPv4 `172.16.0.1/24`; no default gateway |
| Internal subnet | `172.16.0.0/24` |
| DHCP range | `172.16.0.100`–`172.16.0.200` |
| DHCP router / default gateway | `172.16.0.1` |
| DHCP DNS server | `172.16.0.1` |
| Domain | `juancloudsolutions.com` |

The External and Internal interfaces serve different purposes. The External interface connects DC1 to the upstream network through VirtualBox NAT. The Internal interface provides the stable address used by domain services and the client network.

## Initial server configuration

I completed the initial server configuration by:

- Renaming the Windows Server virtual machine to `DC1`.
- Identifying and renaming its network adapters to `External` and `Internal`.
- Assigning `172.16.0.1/24` to the Internal adapter.
- Leaving the Internal adapter's default gateway empty so the External interface provides DC1's upstream default route.

![DC1 hostname verification](../Screenshots/Desktop-Experience/Server-Configuration/01-DC1-Hostname-Verification.png)

*Figure 4. Verification of the DC1 computer name.*

![DC1 network adapter identification](../Screenshots/Desktop-Experience/Server-Configuration/02-DC1-Rename-Net-Adapter.png)

*Figure 5. Identifying and naming DC1's External and Internal network adapters.*

## Network configuration verification

I used PowerShell to inspect the computer name, network adapters, IP configuration, and default route.

### Computer name and network adapters

```powershell
# Verify the computer name
hostname

# Inspect the network adapters
Get-NetAdapter
```

### IP configuration and default route

```powershell
# Inspect the IP configuration
Get-NetIPConfiguration

# Inspect the server's default route
Get-NetRoute -DestinationPrefix "0.0.0.0/0"
```

![DC1 Internal IPv4 verification](../Screenshots/Desktop-Experience/Server-Configuration/04-DC1-Internal-IP-Verification.png)

*Figure 6. Verification of DC1's static Internal IPv4 configuration.*

## DNS client configuration

After DNS was deployed, I configured both DC1 network adapters to use the domain controller's Internal address (`172.16.0.1`) as their DNS server.

The DNS client configuration was refined during subsequent DNS troubleshooting. I disabled DNS registration on the External adapter and configured the DNS Server service to listen only on `172.16.0.1`.

I verified the IPv4 DNS client settings with:

```powershell
Get-DnsClientServerAddress -AddressFamily IPv4
```

The multihomed DNS registration and DNS listening configuration are covered in the [DNS troubleshooting case studies](../Troubleshooting/01-Multihomed-DNS-Registration.md) and [DNS forwarder case study](../Troubleshooting/02-DNS-Forwarder-Reachability.md).

The complete collection of screenshots is available in the [screenshot index](../Screenshots/README.md).
