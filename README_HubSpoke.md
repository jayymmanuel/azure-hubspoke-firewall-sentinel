# 🔥 Azure Hub-and-Spoke Firewall & Sentinel Monitoring Lab

![Azure](https://img.shields.io/badge/Azure-Firewall-0078D4?style=flat&logo=microsoftazure&logoColor=white)
![Sentinel](https://img.shields.io/badge/Microsoft-Sentinel-0078D4?style=flat&logo=microsoft&logoColor=white)
![KQL](https://img.shields.io/badge/KQL-Detection%20Engineering-5C2D91?style=flat)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen?style=flat)

---

## Overview

| Field | Detail |
|---|---|
| **Architecture** | Hub-and-Spoke (1 Hub VNet + 2 Spoke VNets) |
| **Firewall** | Azure Firewall — Standard SKU |
| **Traffic Policy** | Default Deny · FQDN Application Rules |
| **Routing** | User Defined Routes (UDR) — forced egress |
| **Log Ingestion** | Diagnostic Settings → Log Analytics Workspace |
| **Detection** | Microsoft Sentinel — Scheduled Analytics Rule |
| **Visualisation** | Custom Sentinel Workbook (JSON) |
| **Region** | UK South |

---

## Architecture

This lab implements a centralised cloud egress security architecture. Two segmented spoke VNets (Web and Internal) route all outbound traffic through a single Azure Firewall in the Hub VNet via User Defined Routes. The firewall enforces FQDN-based application rules and denies all non-matching traffic by default. Firewall logs stream to a Log Analytics Workspace, which feeds Microsoft Sentinel for automated detection and SOC-level visualisation.

```
Public Internet
      ↑
  Azure Firewall (Hub VNet — 10.10.0.4)
  ├── Spoke Web VNet    (10.11.0.0/16) → vm-web-01      [HTTP/HTTPS allowed to approved FQDNs]
  └── Spoke Internal VNet (10.12.0.0/16) → vm-internal-01 [All traffic denied — default deny]
        ↓
  Log Analytics Workspace (law-azfw-sentinel)
        ↓
  Microsoft Sentinel → Scheduled Analytics Rule → Incident Created
        ↓
  SOC Workbook Dashboard
```

---

## Lab Walkthrough

### Phase 1 — Build the Network (Hub + 2 Spokes)
Created a Resource Group and deployed three Virtual Networks: a Hub VNet to host the Azure Firewall, and two Spoke VNets representing isolated workload environments (Web and Internal), each with dedicated subnets.

### Phase 2 — Hub-and-Spoke Peering
Configured bidirectional VNet peering between the Hub and each Spoke, enabling traffic forwarding through the hub. Both peerings confirmed as Fully Synchronized.

### Phase 3 — Deploy Azure Firewall
Created an Azure Firewall Policy with DNS Proxy enabled, then deployed Azure Firewall (Standard SKU) into the Hub VNet's AzureFirewallSubnet. Private IP: `10.10.0.4`.

### Phase 4 — Forced Routing Through Azure Firewall
Created User Defined Route tables for both spoke subnets with a `0.0.0.0/0 → Virtual Appliance (10.10.0.4)` default route, forcing all outbound traffic through the firewall regardless of destination.

### Phase 5 — Deploy Virtual Machines
Deployed two Windows Server VMs (vm-web-01 and vm-internal-01) into their respective spoke subnets with no public IP, using Azure Bastion for management access.

### Phase 6 — Configure Firewall Rules
Added an Application Rule Collection allowing HTTP/HTTPS from the Web Spoke (10.11.0.0/24) to approved FQDNs. The Internal Spoke has no allow rules — all traffic hits the default deny.

### Phase 7 — Enable Firewall Logging & DNS Configuration
Configured Custom DNS on each VM NIC to point to the firewall (`10.10.0.4`) for FQDN resolution. Firewall Diagnostic Settings were configured via PowerShell script (see [`azure-firewall-diagnostic-setting.ps1`](./azure-firewall-diagnostic-setting.ps1)) after the portal UI did not complete the operation.

### Phase 8 — Validate Traffic Enforcement
Confirmed allow/deny behaviour from both VMs:

| VM | Destination | Result |
|---|---|---|
| vm-web-01 | www.google.com | ✅ Allowed |
| vm-web-01 | www.bbc.co.uk | ❌ Denied |
| vm-internal-01 | www.google.com | ❌ Denied |
| vm-internal-01 | www.netflix.com | ❌ Denied (explicit firewall message) |

KQL query against `AzureDiagnostics` confirmed 1,000+ deny log entries ingested into Log Analytics.

### Phase 9 — Detection Engineering (Microsoft Sentinel)
Connected Sentinel to the Log Analytics Workspace and authored a Scheduled Analytics Rule in KQL. The rule detects when a source IP generates ≥5 firewall deny events within a 5-minute window and automatically creates a Medium severity incident.

**Detection triggered:** vm-internal-01 generated 6 deny events → Sentinel incident created within minutes.

### Phase 10 — SOC Dashboard (Sentinel Workbook)
Deployed a custom Sentinel Workbook via JSON configuration, surfacing three live panels:
- Deny events over time (line chart)
- Top denying source IPs (bar chart)
- Top blocked destination FQDNs (bar chart)

---

## Results

| Metric | Value |
|---|---|
| Total deny events logged | 989+ |
| Top denying IP | 10.12.1.4 (vm-internal-01) — 795 denies |
| Top blocked destination | www.bing.com — 360 denies |
| Detection rule trigger time | < 5 minutes after traffic generation |
| Sentinel incident auto-created | ✅ Yes — with src_ip and DenyCount |

---

## Repository Files

| File | Description |
|---|---|
| [`AzFW-HubSpoke-Sentinel-Lab.pdf`](./AzFW-HubSpoke-Sentinel-Lab.pdf) | Full lab write-up with screenshots |
| [`azure-firewall-diagnostic-setting.ps1`](./azure-firewall-diagnostic-setting.ps1) | PowerShell script to configure Diagnostic Settings via CLI |
| [`wl_demo_threat_ips.csv`](./wl_demo_threat_ips.csv) | Watchlist of threat IPs used for SOC workbook threat correlation |

---

## Skills Demonstrated

`Azure Networking` · `Hub-and-Spoke Architecture` · `Azure Firewall` · `Firewall Policy` · `FQDN Application Rules` · `User Defined Routes (UDR)` · `DNS Proxy Configuration` · `Log Analytics` · `KQL` · `Microsoft Sentinel` · `Detection Engineering` · `Incident Automation` · `SOC Workbook Authoring` · `PowerShell Scripting` · `Diagnostic Settings`

---

> **Disclaimer:** This lab was built in a personal Azure subscription for educational purposes. All resources have been deprovisioned. No sensitive data is present in this repository.
