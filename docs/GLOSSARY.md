# 📖 Glossary

Short definitions of the terms used across the NetWatch NOC documents.

| Term | Meaning |
|:---|:---|
| **NOC** | Network Operations Center: the team or place that watches a network, answers alerts and handles incidents |
| **hAP Lite** | A small MikroTik home router (RB941-2nD) with four 10/100 Ethernet ports and a 2.4 GHz radio; the physical router of this lab |
| **RouterOS** | The operating system of MikroTik routers |
| **CHR** | Cloud Hosted Router: RouterOS as a virtual machine, used here inside GNS3 |
| **GNS3** | A network simulator that wires virtual routers and hosts together on one laptop |
| **VirtualBox** | The hypervisor that runs the Ubuntu and CHR virtual machines |
| **Bridged adapter** | A VirtualBox network mode that puts the VM directly on the laptop's physical network, as if it had its own cable |
| **Host-only adapter** | A VirtualBox network mode that links VMs and the laptop on a private network with no outside access |
| **WinBox** | The MikroTik program for managing a router from Windows |
| **WAN / LAN** | Wide Area Network (the side towards the Internet) / Local Area Network (the side the router serves) |
| **Station mode** | A wireless mode in which the router joins another access point as a client |
| **Bridge** | A software switch that joins several router ports into one Layer-2 network |
| **DHCP** | Protocol that hands out IP addresses automatically; a DHCP **pool** is the range it may give out |
| **Default route** | The route `0.0.0.0/0`, used for every destination with no more specific route |
| **Connected route** | A route the router adds by itself for a network on one of its own interfaces |
| **NAT / masquerade** | Rewriting the source address of outgoing traffic to the router's WAN address |
| **input / forward** | Firewall chains: traffic to the router itself / traffic passing through it |
| **established, related, invalid** | Connection states: part of a known connection / linked to one, such as an error message / matching no known connection |
| **dstnat** | Rewriting the destination address, as port forwarding does; `!dstnat` means "not port-forwarded" |
| **RFC 1918** | The standard that reserves `10.0.0.0/8`, `172.16.0.0/12` and `192.168.0.0/16` for private networks |
| **ICMP** | The protocol behind `ping`; used to check whether a device answers |
| **SNMP** | Simple Network Management Protocol: a monitoring server asks a device for values such as CPU load, traffic and uptime |
| **Zabbix** | Open-source monitoring software that collects values, shows dashboards and raises alerts |
| **Item** | In Zabbix, one value collected from a host, for example ICMP response time |
| **Trigger** | In Zabbix, a rule on an item that marks a problem, for example "no ping reply for 3 minutes" |
| **Action** | In Zabbix, what happens when a trigger fires, for example sending a notification |
| **Incident** | An unplanned event that stops or degrades a service |
| **RCA** | Root Cause Analysis: finding and proving why an incident happened |
| **Safe Mode** | A RouterOS mode that undoes the session's changes if the connection drops |
| **Backup / export** | A binary full copy of the router (`.backup`) / readable configuration text (`.rsc`) |
