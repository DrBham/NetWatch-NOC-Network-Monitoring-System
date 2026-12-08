# 🔌 Phase 1 — Network Lab Preparation
![Stage](https://img.shields.io/badge/phase-1_IN_PROGRESS-2563eb?style=flat-square) ![Active](https://img.shields.io/badge/subphase-1.1_PHYSICAL_CONNECTION-f59e0b?style=flat-square)

> [!IMPORTANT]
> **Current active subphase: 1.1 — Physical Connection.** This file is an implementation checklist, not a report of completed configuration.

## 🎯 Phase outcomes

| Subphase | Objective | Expected evidence | Status |
|:---|:---|:---|:---|
| **1.1 · Physical Connection** | Connect Windows laptop and hAP Lite safely, without disturbing home networking | Ethernet link and management access validated | 🔵 In progress |
| **1.2 · Basic Router Configuration** | Implement planned custom Wi-Fi WAN and Ethernet LAN while preserving management access | Validated RouterOS configuration | ⚪ Not started |
| **1.3 · Connectivity Validation** | Test interface state, addressing, gateway, ICMP and Internet reachability | Actual connectivity test results | ⚪ Not started |
| **1.4 · Security and Backup** | Restrict management access; verify firewall and backups | Security checklist and recoverable configuration | ⚪ Not started |

## 🗺️ Planned roles

| Wireless WAN | Ethernet LAN | Virtual monitoring |
|:---|:---|:---|
| `wlan1` as 2.4 GHz WPA2 client of the home network | `bridge-lan` gateway `10.77.10.1/24` | Ubuntu bridged LAN; CHR management on a separate Host-only segment |

The planned addressing details are in [IP-PLAN.md](../IP-PLAN.md), and the network diagram is in [ARCHITECTURE.md](../ARCHITECTURE.md).

## 📚 Theory

The mastery gate below asks for these ideas in plain words.

### WAN and LAN

The **WAN** is the side of the router that leads to the Internet; here it is `wlan1`, joined to the home Wi-Fi. The **LAN** is the side the router serves; here it is `bridge-lan` with the Ethernet ports. The router forwards traffic between the two and usually protects the LAN from the WAN with its firewall.

### Station mode

A MikroTik wireless interface in **station** mode works like a laptop Wi-Fi card: it joins another access point instead of offering its own network. It takes an address from the home router through a DHCP client.

### Bridge

A **bridge** joins several ports into one Layer-2 network, like a small switch inside the router. The LAN address `10.77.10.1/24` sits on the bridge, so a device on any bridged port reaches the same gateway.

### Connected route and default route

A **connected route** appears by itself when an address is set on an interface: the router then knows that network is directly attached. A **default route** (`0.0.0.0/0`) tells the router where to send everything else. On the hAP Lite the DHCP client on `wlan1` will add the default route towards the home router.

### Source NAT (masquerade)

The home router knows nothing about `10.77.10.0/24`. **Masquerade** rewrites the source address of LAN traffic leaving `wlan1` to the hAP Lite WAN address, so replies come back to the hAP Lite, which passes them to the right LAN device.

### Safe Mode, backup and export

**Safe Mode** in WinBox or the terminal undoes changes made in the session if the connection drops, which protects against locking yourself out. A **backup** (`.backup`) is a full binary copy for the same device and may hold passwords. An **export** (`.rsc`) is readable configuration text; it is reviewed and cleaned before anything is published.

## 🛡️ Safety and acceptance gates

| Gate | Requirement |
|:---|:---|
| 🔌 Physical safety | Inspect cabling and link LEDs; do not connect the lab router upstream by Ethernet without an approved design |
| 🔐 Management access | Confirm WinBox access before and after any future changes |
| 💾 Backup | Preserve existing backup copies before a destructive change |
| 🧱 Firewall | Do not remove default protections before replacements are prepared and validated |
| 🧪 Evidence | Use a small number of meaningful, sanitized results; never publish raw backups or credentials |
| 🎓 Mastery | Explain WAN versus LAN, default and connected routes, and recovery procedure |

## 🚀 Phase 1.1 check steps

> [!NOTE]
> This is the guide for the coming run. Every step only reads state; nothing on the router changes. Results will be recorded here after the run.

| Step | Action | Expected result |
|:---|:---|:---|
| 1 | Plug the laptop Ethernet into **ether2, ether3 or ether4** of the hAP Lite. Leave `ether1` free: the default configuration treats it as the WAN port. | The LED of that port lights up |
| 2 | In PowerShell run `Get-NetAdapter -Name Ethernet` | `Status` is `Up`, `LinkSpeed` is `100 Mbps` (the hAP Lite ports are 10/100) |
| 3 | Run `Get-NetIPAddress -InterfaceAlias Ethernet -AddressFamily IPv4` | An address from the router's current LAN, for example `192.168.88.x` while the default configuration is in place. `169.254.x.x` means no DHCP reply. |
| 4 | Open WinBox, tab **Neighbors** | The hAP Lite is listed; connect by MAC first, then by IP |
| 5 | In the router terminal run `/interface print`, `/ip address print` and `/ip dhcp-server lease print` | The port in use shows flag `R` (running); the laptop appears as a lease |
| 6 | Check the home network: the laptop Wi-Fi and other home devices still reach the Internet | No change for the home network |
| 7 | Save a few sanitized screenshots (hide MAC addresses and serial numbers) | Evidence ready for review |

## 🛠️ Phase 1.1 troubleshooting

Likely problems during the check, with the first thing to look at. Not yet observed in this lab.

| Symptom | Likely cause | Check |
|:---|:---|:---|
| Port LED stays off | Bad cable, loose plug, or the laptop Ethernet is disabled | Try another cable and port; `Get-NetAdapter` shows `Disabled` or `Disconnected` |
| Link up but address is `169.254.x.x` | No DHCP reply: the laptop is on `ether1` or the router has no DHCP server on that port | Move to `ether2`–`ether4`; check `/ip dhcp-server print` |
| WinBox Neighbors list is empty | Windows Firewall blocks the discovery traffic, or WinBox listens on the wrong adapter | Allow WinBox in Windows Firewall; connect by IP instead |
| Laptop loses Internet after plugging in | Windows now prefers the Ethernet default route, but the hAP Lite has no working WAN yet | `Get-NetRoute -DestinationPrefix 0.0.0.0/0` and compare `RouteMetric`; unplug to restore |
| Login fails | The router has a non-default password | Use the password set during Phase 0; never reset the router in this subphase |

## 📍 Current next action

Verify the existing cable from Windows Ethernet to a LAN port on the hAP Lite, confirm physical link and WinBox access, and report the result before continuing to subphase 1.2.

**No custom router configuration, Zabbix installation, or CHR deployment has been performed as part of Phase 1 yet.**
