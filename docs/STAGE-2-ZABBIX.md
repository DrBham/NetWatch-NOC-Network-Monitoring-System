# Stage 2: Ubuntu VM and Zabbix

**In progress.** Results on this page are from 2026-12-31. Zabbix is not installed yet.

| Part | Status |
|---|---|
| Stable Internet path through the hAP Lite | Done |
| Ubuntu Server VM with two network adapters | Installed; answers on both addresses |
| Login, SSH session, time zone and clock, reboot test, snapshot | To do |
| Zabbix installation | To do |

Terms are explained in the [glossary](GLOSSARY.md). Addresses come from the [IP plan](IP-PLAN.md).

## WAN moved from Wi-Fi to cable

Stage 1 used the hAP Lite Wi-Fi (`wlan1`) as WAN. The link kept dropping, so the WAN now runs on a cable from the home router to `ether1`.

| Measured from the laptop | `wlan1` (Wi-Fi) | `ether1` (cable) |
|---|---|---|
| Internet | Down twice, for 57 and at least 36 seconds | 837 of 837 pings answered in 15 minutes |
| LAN pings to `10.77.10.1` | All answered | All answered |
| Router log | `lost connection, no beacons received` | Not checked |

The router stayed reachable during each outage, so the fault was on the Wi-Fi side and not in the lab LAN. The signal was good (-55 dBm). The root cause was not found. Replies from `8.8.8.8` over the cable took 39 ms on average and 56 ms at most.

### What changed on the router

The order matters: the firewall must cover `ether1` before the cable goes in.

1. Create the interface list `WAN` with `ether1` and `wlan1`, and remove `ether1` from `MGMT`. Management is then possible from `bridge-lan` only.
2. Use the list `WAN` in both WAN drop rules and in the masquerade rule.
3. Add a DHCP client on `ether1`.
4. Connect the home router to `ether1`.
5. Disable the DHCP client on `wlan1`, then `wlan1` itself.

![Interface list members: MGMT holds bridge-lan, WAN holds ether1 and wlan1](images/stage-2-interface-lists.png)

*Firewall and NAT rules now refer to the list `WAN` instead of one port.*

![DHCP client on ether1 bound, client on wlan1 disabled](images/stage-2-wan-dhcp-client.png)

*`bound` on `ether1` means the router received an address over the cable. The addresses are covered.*

Configuration: [`hap-lite.rsc`](../configs/public/hap-lite.rsc).

## Ubuntu Server VM

| Setting | Value |
|---|---|
| Hypervisor | VirtualBox 7.2.14 on Windows 11 |
| System | Ubuntu Server 26.04.1 LTS; the ISO matched the official SHA256 checksum |
| Resources | 2 CPUs, 3072 MB RAM, 25 GB dynamic disk |
| Adapter 1 | Bridged to the laptop Ethernet, `enp0s3` in Ubuntu |
| Adapter 2 | Host-only, `enp0s8` in Ubuntu |
| Storage | Whole disk, no LVM |

Both addresses were set in the Ubuntu installer:

| Interface | Address | Gateway and DNS |
|---|---|---|
| `enp0s3` | `10.77.10.20/24` | `10.77.10.1` |
| `enp0s8` | `192.168.56.20/24` | None, so Ubuntu keeps one default route |

![Ubuntu installer with static addresses on both interfaces](images/stage-2-ubuntu-network.png)

*Both interfaces show `static`. The hardware addresses are covered.*

## Test results so far

Run on 2026-12-31 from the laptop, with its Wi-Fi off.

| Test | Result |
|---|---|
| Laptop Ethernet with static `10.77.10.10` | Reaches the router, the Internet and DNS through `10.77.10.1` |
| 15 minutes of ping to `8.8.8.8` over `ether1` | 837 sent, 0 lost |
| Ping `10.77.10.20` and `192.168.56.20` after the installation | Both answer |
| TCP port 22 (SSH) on `10.77.10.20` | Open |

Not tested yet: an SSH login, the routes and Internet access from inside the finished VM, a VM reboot test, and access from the home network to the router through `ether1`. The firewall rules for `ether1` were checked in WinBox only.
