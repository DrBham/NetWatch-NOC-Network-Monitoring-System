# 🧮 IP Addressing Plan
![Addressing](https://img.shields.io/badge/IP_plan-STAGE_1_APPLIED-2563eb?style=flat-square)

> [!NOTE]
> Applied: the hAP Lite addresses and DHCP pool ([stage 1](STAGE-1-ROUTER.md)), and the Windows and Ubuntu addresses ([stage 2](STAGE-2-ZABBIX.md)). All other addresses are still **planned**.

## 🤔 Why these addresses

| Rule | Reason |
|:---|:---|
| Lab networks use `10.77.x.0/24` | `10.0.0.0/8` is a private range (RFC 1918). Home routers usually hand out `192.168.0.x` or `192.168.1.x`, and the MikroTik default LAN is `192.168.88.0/24`, so `10.77` is unlikely to clash with the home network. If the lab LAN matched the upstream network, the hAP Lite would see the same network on two sides and could not route between them. |
| Third octet shows the role | `10` = physical LAN, `20` = virtual lab LAN behind CHR. A glance at an address tells where the device sits. |
| Static addresses stay below `.100` | Gateway `.1`, Windows `.10`, Zabbix `.20`. The DHCP pool starts at `.100`, so the router never hands a static address to another client. |
| Host-only uses `192.168.56.0/24` | This is the VirtualBox default Host-only network, already used by the other home labs. The laptop side normally takes `.1`. |
| No gateway on Host-only adapters | Ubuntu keeps one default route, via `10.77.10.1`. Two default gateways on one host make the outgoing path unpredictable. |

## 🌍 WAN and physical LAN

| Device / interface | Address | Assignment | Role |
|:---|:---|:---|:---|
| hAP Lite `ether1` | Upstream network | DHCP client, applied | WAN by cable to the home router |
| hAP Lite `bridge-lan` | `10.77.10.1/24` | Static, applied | LAN gateway |
| Windows Ethernet | `10.77.10.10/24` | Static, applied | Host administration |
| Ubuntu Zabbix bridged | `10.77.10.20/24` | Static, applied | Monitoring and Internet via gateway `.1` |
| MikroTik DHCP pool | `10.77.10.100–200` | Dynamic, applied | Client allocations |

## 🧪 Virtual management and GNS3

| Device / interface | Address | Default gateway |
|:---|:---|:---|
| Windows VirtualBox Host-only | `192.168.56.1/24` | None |
| Ubuntu Zabbix Host-only | `192.168.56.20/24` | None |
| CHR1 `ether1` management | `192.168.56.30/24` | None on management segment |
| CHR1 `ether2` virtual LAN | `10.77.20.1/24` | Routing to be designed |
| Optional CHR2/Linux host | TBD | Subject to stage 4 design |

## 🔎 Before applying addresses

| Check | Reason |
|:---|:---|
| 🔍 Inspect inactive VPN/VM subnets | Avoid address conflicts |
| 🔧 Confirm the Host-only adapter is `192.168.56.1` | A `169.254.x.x` address there means the adapter has no valid configuration |
| 🔒 Separate LAN and upstream DHCP | Prevent overlap with home network |
| 📡 Confirm static IPs unused | Pool exclusion alone does not guarantee no manually assigned duplicate |
| 🔁 Test both directions | Routing, return path and firewall must agree |
