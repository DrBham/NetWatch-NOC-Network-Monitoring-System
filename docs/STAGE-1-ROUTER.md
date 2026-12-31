# Stage 1: hAP Lite as the lab gateway

**Completed on 2026-12-30** on a MikroTik hAP Lite (RB941-2nD) with RouterOS 7.25.2.

> [!NOTE]
> This page records the router as tested on 2026-12-30, with Wi-Fi as WAN. On 2026-12-31 the WAN moved to a cable on `ether1` because the Wi-Fi link kept dropping. See [the change in stage 2](STAGE-2-ZABBIX.md#wan-moved-from-wi-fi-to-cable). The configuration file already has the new settings.

The router joins the home Wi-Fi as a client and gives the lab its own wired network. The laptop gets an address from the router and reaches the Internet through it. New connections from the home network into the router are blocked.

```mermaid
flowchart LR
    I["Internet"] --- H["Home router"]
    H -. "Wi-Fi, 2.4 GHz" .-> R["hAP Lite<br/>wlan1: WAN, DHCP client<br/>bridge-lan: 10.77.10.1/24"]
    R -- "Cable, ether2" --> L["Laptop<br/>10.77.10.100-200 by DHCP"]
```

Configuration: [`hap-lite.rsc`](../configs/public/hap-lite.rsc). Terms are explained in the [glossary](GLOSSARY.md).

## What was configured

| Part | Setting | Why |
|---|---|---|
| LAN | `bridge-lan` joins `ether2`, `ether3` and `ether4` | Three ports act as one network |
| Spare port | `ether1` stays outside the bridge | A way in if the LAN is misconfigured |
| Addressing | `10.77.10.1/24`, DHCP pool `10.77.10.100-10.77.10.200` | Addresses below `.100` stay free for fixed devices |
| WAN | `wlan1` in station mode, address by DHCP client | No cable to the home router is needed |
| NAT | `masquerade` on traffic leaving through `wlan1` | The home router does not know the lab network |
| DNS | Router answers requests from the LAN | Clients need only one address, the gateway |
| Services | Telnet, FTP, WWW, API and API-SSL off; SSH and WinBox on | Fewer ways in |
| Management | MAC WinBox and neighbor discovery only on `ether1` and `bridge-lan` | The IP firewall does not filter MAC access |
| IPv6 | Off | The firewall rules cover IPv4 only |

![Bridge ports ether2, ether3 and ether4 in bridge-lan](images/stage-1-bridge-ports.png)

*The three LAN ports. `I` (inactive) means no cable was connected yet.*

![DHCP client on wlan1 with status bound](images/stage-1-dhcp-client.png)

*`bound` means the router received an address from the home network.*

![RouterOS service list with unused services disabled](images/stage-1-services.png)

*`X` marks a disabled service.*

## Firewall

RouterOS reads the rules from top to bottom and stops at the first match.

| # | Chain | Match | Action | Purpose |
|---|---|---|---|---|
| 0 | input | established, related | accept | Replies to the router |
| 1 | input | invalid | drop | Broken packets to the router |
| 2 | input | from `wlan1` | drop | New connections from the home network to the router |
| 3 | forward | established, related | accept | Replies to the LAN |
| 4 | forward | invalid | drop | Broken packets through the router |
| 5 | forward | from `wlan1`, NAT state `!dstnat` | drop | New connections from the home network to the LAN |

`input` is traffic to the router itself; `forward` is traffic passing through it.

## Test results

Run on 2026-12-30 from the laptop.

| Test | Result |
|---|---|
| DHCP | Laptop received `10.77.10.200` from `10.77.10.1` |
| `ping 8.8.8.8` on the router | Replies in about 38 ms |
| `tracert -d -h 3 8.8.8.8`, laptop Wi-Fi off | Hop 1 `10.77.10.1`, hop 2 the home router |
| `ping google.com`, laptop Wi-Fi off | 4 of 4 replies, so DNS works too |
| Ports from the LAN | 22 and 8291 open; 21, 23, 80, 443, 8728 and 8729 closed |
| Access from the home Wi-Fi to the router WAN address | No ping reply; ports 22, 53, 80 and 8291 blocked |
| IPv6 ping to the router, after the fix below | No reply |
| Router reboot | Address, Internet and DNS work again |

Not tested: a new connection from the home network to a device behind the router (rule 5). The rule was checked in the exported configuration only.

## Problems found and fixed

| Problem | Cause | Fix |
|---|---|---|
| WinBox showed the router but timed out on `10.77.10.1` | The cable went to the home router instead of the laptop, so the laptop only saw the router through the home network | Connected the laptop directly to `ether2` |
| Rule 5 did not block new connections to the LAN | NAT state was `dstnat` instead of `!dstnat`, so the rule matched only port-forwarded traffic | Added the `!` (not) |
| Router still answered over IPv6 after the first hardening round | IPv6 had not been disabled | Enabled **Disable IPv6** in **IPv6 > Settings** and rebooted |

![Rule 5 with the exclamation mark set on Connection NAT State](images/stage-1-block-wan-to-lan.png)

*Rule 5 after the correction. The `!` before `dstnat` means "not".*

## Rebuild it

1. Back up the router. In **System > Reset Configuration**, tick **No Default Configuration**.
2. Connect the laptop to `ether1`, log in by MAC address in WinBox, and set an admin password.
3. Apply the settings from [`hap-lite.rsc`](../configs/public/hap-lite.rsc). It uses `ether1` as WAN.
4. Move the laptop cable to `ether2`, connect the home router to `ether1`, and repeat the tests above.

The published file is an edited copy of the working router's export. The copy itself has not been imported into another router.

> [!WARNING]
> Do not connect the home router to `ether2`, `ether3` or `ether4`. The lab DHCP server would then answer devices on the home network.
