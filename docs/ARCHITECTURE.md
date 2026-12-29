# 🏗️ Network Architecture
![Design](https://img.shields.io/badge/design-PROPOSED-f59e0b?style=flat-square) ![Network](https://img.shields.io/badge/topology-NOT_DEPLOYED-64748b?style=flat-square)

> [!IMPORTANT]
> This is the **planned design**. Link behavior, IP assignments and service operation are not yet validated on the proposed custom network.

## 📝 Plain summary

The lab uses three small networks. The hAP Lite joins the home Wi-Fi as a client and builds its own wired network for the laptop and the Zabbix server. The Zabbix server also has a second, private link inside the laptop to a virtual MikroTik router (CHR), which has its own test network behind it. Zabbix checks every device on these networks and raises an alert when one stops answering.

## 🤔 Why this design

| Choice | Reason | Trade-off |
|:---|:---|:---|
| hAP Lite `wlan1` as WAN (station mode) | No cable is needed between the home router and the hAP Lite, and the laptop Ethernet port is free for the lab LAN | A Wi-Fi WAN is slower and less stable than a cable; the hAP Lite radio is 2.4 GHz only |
| Separate LAN `10.77.10.0/24` behind the hAP Lite | Lab changes and simulated outages stay off the home network | Home devices cannot reach lab hosts; the lab does not need that |
| Ubuntu **Bridged** adapter on the laptop Ethernet | The VM appears as its own device on the lab LAN and reaches the hAP Lite directly | Works only while the laptop Ethernet link is up |
| Ubuntu **Host-only** adapter for CHR management | A private laptop-only network that exists even without a cable; the other home labs manage CHR the same way | No Internet on this segment; it carries management traffic only |
| Zabbix on two directly connected segments | Zabbix reaches the hAP Lite and CHR1 without any routing | Hosts behind CHR (`10.77.20.0/24`) need a route on Ubuntu via `192.168.56.30` and a return path |

## 🧱 Core components

| 🏠 Physical / host | 🖥️ Virtual / monitoring |
|:---|:---|
| Windows 11 laptop, 12 GB RAM | Ubuntu Server 24.04 LTS, Zabbix 7.0 LTS preferred pending installation check |
| hAP Lite with wireless `wlan1` WAN | VirtualBox Bridged NIC on Ethernet for Zabbix LAN |
| Wi-Fi home upstream: 2.4 GHz WPA2/CCMP | VirtualBox Host-only NIC for CHR management |
| LAN via MikroTik Ethernet bridge | MikroTik CHR via VirtualBox integration with GNS3 |

## 🗺️ Logical connections

```mermaid
flowchart LR
    A["🏠 Upstream Wi-Fi"] -. "wlan1 station / WAN DHCP" .-> B["📡 hAP Lite"]
    B --> C["🔗 LAN 10.77.10.0/24"]
    C --> W["💻 Windows Ethernet"]
    C --> Z["🖥️ Ubuntu Zabbix<br/>10.77.10.20"]
    Z --- H["🔧 Host-only<br/>192.168.56.0/24"]
    H --- R["🌐 CHR ether1<br/>192.168.56.30"]
    R --- L["🧪 CHR ether2<br/>10.77.20.0/24"]
    classDef physical fill:#dcfce7,stroke:#16a34a,color:#166534
    classDef virtual fill:#dbeafe,stroke:#2563eb,color:#1e40af
    class B,C,W physical
    class Z,H,R,L virtual
```

## 🔀 Network roles

| Segment | Design role | Routing requirement |
|:---|:---|:---|
| `10.77.10.0/24` | Physical LAN / Zabbix internet and hAP Lite monitoring | Default route via `10.77.10.1` for Internet |
| `192.168.56.0/24` | VirtualBox host-only CHR management | Directly connected between configured VM NICs; no extra default gateway |
| `10.77.20.0/24` | CHR simulation subnet | Routing and return path required if monitoring hosts behind CHR |

## ⚠️ Validation gates

| Risk / dependency | Planned validation |
|:---|:---|
| Wi-Fi WAN station association | Validate WPA2 and routing in stage 1 |
| Custom LAN vs existing router config | Backup, phased change and security testing |
| Bridged VirtualBox to physical Ethernet | Confirm VM reaches hAP Lite and Internet in stage 2 |
| RAM/storage pressure | Deploy gradually and measure actual usage |
| Multi-subnet reachability | Check return route and firewall before incident tests |

## 📡 How monitoring will work

Planned for stages 3 to 5; nothing below is deployed yet.

```mermaid
sequenceDiagram
    participant Z as Zabbix server
    participant D as Router (hAP Lite or CHR)
    participant O as Operator
    Z->>D: ICMP ping and SNMP GET (every polling interval)
    D-->>Z: Reply: latency, uptime, CPU, interface counters
    Z->>Z: Store values as items, evaluate triggers
    Note over Z: No reply for the trigger period: problem event
    Z->>O: Action sends a notification
    O->>D: Investigate and recover
    Z->>O: Recovery event when replies return
```

| Check | Protocol | Answers the question |
|:---|:---|:---|
| Availability | ICMP | Does the device answer at all, and how fast? |
| Device health | SNMP | Uptime, CPU load, memory where supported |
| Interfaces | SNMP | Is a port up, and how much traffic passes? |

ICMP needs no extra service on the device, but its firewall must let ping from the Zabbix server through. SNMP must be enabled on each router with a community or user that only the Zabbix server may use; that value stays out of the repository.

## 📦 Rebuildability

The final repository is planned to include tested, sanitized `.rsc` examples, GNS3 wiring guidance, installation steps, and connectivity tests. **This diagram alone is not a runnable lab.**
