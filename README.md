<div align="center">

# NetWatch NOC

**Network monitoring and incident management lab with MikroTik, GNS3, Ubuntu Server, and Zabbix**

![Status](https://img.shields.io/badge/Status-Stage%201%20of%206%20completed-2563eb?style=flat-square)
![Type](https://img.shields.io/badge/Type-Network%20Operations%20Lab-0f766e?style=flat-square)

[Architecture](docs/ARCHITECTURE.md) · [IP Plan](docs/IP-PLAN.md) · [Stage 1 results](docs/STAGE-1-ROUTER.md) · [Stage 2 progress](docs/STAGE-2-ZABBIX.md) · [Glossary](docs/GLOSSARY.md)

</div>

## Overview

NetWatch NOC is a home lab for practising network operations: monitoring devices, raising alerts, and handling incidents end to end. It combines a physical MikroTik hAP Lite, virtual MikroTik CHR routers in GNS3, and a Zabbix server on Ubuntu.

The lab is built in stages, from the physical router to simulated incidents. Results are published only after they have been tested.

> [!IMPORTANT]
> **The router works; monitoring does not exist yet.** The hAP Lite is tested as the lab gateway. The Ubuntu VM is installed and its setup is in progress. Zabbix and the virtual routers have not been built.

## Goals

| Area | Target |
|---|---|
| **Monitoring** | ICMP and SNMP checks for availability, interfaces, CPU, memory, and uptime where the device supports them |
| **Alerting** | Zabbix triggers, dashboards, and notifications |
| **Incidents** | Controlled outages, investigation, and recovery testing |
| **Documentation** | Reproducible setup with sanitized configurations and test evidence |

**Stack:** MikroTik RouterOS (hAP Lite and CHR), GNS3, Oracle VirtualBox, Ubuntu Server, Zabbix.

## Progress

| Stage | Scope | Status |
|---|---|---|
| **0 · Design** | Network design and IP addressing plan | Completed |
| **1 · Network preparation** | Physical connection, router setup, connectivity, security and backup | [Completed](docs/STAGE-1-ROUTER.md) |
| **2 · Zabbix deployment** | Ubuntu VM, networking, Zabbix installation and validation | [In progress](docs/STAGE-2-ZABBIX.md) |
| **3 · Physical monitoring** | SNMP, host integration, dashboard for the hAP Lite | Not started |
| **4 · Virtual network** | CHR topology in GNS3, multi-device monitoring | Not started |
| **5 · Incidents** | Triggers, alerts, outage simulations, recovery | Not started |
| **6 · Final release** | Acceptance tests, documentation review, demonstration | Not started |

## Architecture

```mermaid
flowchart TB
    UP["Home router"] -- "Cable, ether1 (WAN)" --> R["hAP Lite<br/>LAN gateway: 10.77.10.1"]
    R --> N["NetWatch LAN<br/>10.77.10.0/24"]
    N --> W["Windows host<br/>Ethernet: 10.77.10.10"]
    N --> Z["Ubuntu + Zabbix<br/>Bridged: 10.77.10.20"]
    Z --- H["VirtualBox Host-only<br/>192.168.56.0/24"]
    H --- C["MikroTik CHR 1<br/>Mgmt: 192.168.56.30"]
    C --- G["GNS3 lab LAN<br/>10.77.20.0/24"]
```

Built and tested: the cable WAN, the hAP Lite and the NetWatch LAN. In progress: Ubuntu, which runs as a VM on the laptop and needs no cable of its own. Planned: Zabbix, the CHR router and the GNS3 LAN.

## Documentation

| Document | What it covers |
|---|---|
| [Architecture](docs/ARCHITECTURE.md) | Networks, components, the reason for each design choice, and the planned monitoring flow |
| [IP addressing plan](docs/IP-PLAN.md) | Address of every device, whether it is applied, and why it was chosen |
| [Stage 1: router](docs/STAGE-1-ROUTER.md) | Configuration, firewall, test results, and problems fixed on the hAP Lite |
| [Stage 2: Ubuntu VM and Zabbix](docs/STAGE-2-ZABBIX.md) | WAN change, VM settings, and test results so far |
| [hAP Lite configuration](configs/public/hap-lite.rsc) | Sanitized RouterOS configuration with placeholders for the Wi-Fi name and password |
| [Glossary](docs/GLOSSARY.md) | Short definitions of the terms used here |

The CHR configuration, GNS3 rebuild steps, the Zabbix setup guide, and incident test results will be added as each stage is completed.

## Scope

**Out of scope:** high-availability clusters, paid cloud infrastructure, production-scale BGP/OSPF, full SIEM/SOC tooling, and alternative monitoring stacks such as Prometheus/Grafana or LibreNMS.

**Not published:** device backups, unreviewed RouterOS exports, passwords, Wi-Fi keys, SNMP secrets, private keys, identifying device details, and VM disk images. Every `.rsc` shared here comes from a working device, is sanitized, and states what was not tested.

This is an educational home lab, not a production-ready system.

## License

Released under the [MIT License](LICENSE).
