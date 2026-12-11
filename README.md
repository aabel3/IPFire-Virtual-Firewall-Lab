# IPFire Virtual Firewall Lab

A hands-on **network security** lab on **Oracle VirtualBox** that builds a virtual firewall with **IPFire**: a **GREEN + RED** installation that protects an **Ubuntu client** on the GREEN network, managed through the IPFire **WebGUI**, with a working **DNS** configuration (checked against Google's `8.8.8.8`), an **Intrusion Prevention System (IPS)** running on both interfaces, and an **NTP time server** setup.

![Hypervisor](https://img.shields.io/badge/Hypervisor-VirtualBox-183A61)
![Firewall](https://img.shields.io/badge/Firewall-IPFire%202.29-E5004B)
![Zones](https://img.shields.io/badge/Zones-GREEN%20and%20RED-2E7D32)

**Last updated:** December 10, 2026

---

## 📚 Project Objectives

- Install IPFire in a VM and set up a **GREEN + RED** network
- Connect an Ubuntu VM to the GREEN network and reach the IPFire **WebGUI** from it
- Configure and verify the IPFire **DNS** servers, including `8.8.8.8` in **OK** status
- Enable the **Intrusion Prevention System** on RED and GREEN with a rule set that includes `web_client` rules
- Enable the **time server** and synchronise with an NTP pool zone
- Understand the concepts: firewall zones, stateful inspection, IPS, DNS and NTP

---

## 🗺️ Network Topology

[![Network diagram](screenshots/01-network-diagram.png)](screenshots/01-network-diagram.png)

Addressing and device roles are in [docs/topology.md](docs/topology.md).

---

## 📂 Repository Layout

```
IPFire-Virtual-Firewall-Lab/
├── README.md
├── .gitignore
├── configs/
│   └── ipfire-settings.txt      # every setting used, secrets as placeholders
├── docs/
│   ├── topology.md              # addressing, adapters, device roles
│   ├── setup.md                 # step-by-step build (Parts 1-8)
│   ├── concepts.md              # zones, stateful firewall, IPS, DNS, NTP
│   ├── verification.md          # checks, expected results and evidence
│   └── troubleshooting.md
├── scripts/
│   └── verify-firewall.sh       # checks run from the GREEN client
└── screenshots/                 # 7 numbered screenshots (personal details redacted)
```

---

## 🧰 Requirements

- A PC with **Oracle VirtualBox** and about 8 GB of RAM
- The **IPFire 2.29** ISO (free download from ipfire.org)
- An **Ubuntu** VM for the GREEN network
- An internet connection shared with the host (IPFire's RED side gets its address by DHCP)

---

## ⚙️ Setup

The full walkthrough is in [docs/setup.md](docs/setup.md). In short:

1. Create the IPFire VM (Linux, 64-bit) with **two network adapters**: Adapter 1 for RED, Adapter 2 for GREEN.
2. Boot the ISO and run the installer: language, keyboard, time zone, hostname `ipfire`, domain `localdomain`, root and admin passwords.
3. In the network setup choose **GREEN + RED**, assign the drivers to the right adapters, set GREEN to `192.168.1.1/24` and RED to **DHCP**.
4. Put the Ubuntu VM on the GREEN network with an address in `192.168.1.0/24` and `192.168.1.1` as gateway and DNS.
5. Open `https://192.168.1.1:444` from the Ubuntu VM and log in as `admin`.
6. Configure **DNS**, the **IPS** and the **time server** in the WebGUI.

---

## 🖥️ Configuration

The complete list is in [configs/ipfire-settings.txt](configs/ipfire-settings.txt).

### Addressing

| Device | Interface | Address | Method |
|--------|-----------|---------|--------|
| IPFire | GREEN (Adapter 2) | `192.168.1.1/24` | static |
| IPFire | RED (Adapter 1) | assigned by the upstream network | DHCP |
| Ubuntu client | GREEN | `192.168.1.x/24`, gateway and DNS `192.168.1.1` | static or IPFire DHCP |

### IPFire services

| Service | Setting |
|---------|---------|
| WebGUI | `https://192.168.1.1:444` |
| DNS | ISP-assigned servers, the IPFire DNS server and `8.8.8.8` (Google) |
| IPS | Enabled on RED and GREEN, provider rule set with `web_client` rules |
| Time server | NTP pool zone for Canada (`ca.pool.ntp.org`) |

---

## ✅ Usage & Verification

Details and expected results are in [docs/verification.md](docs/verification.md).

From the Ubuntu client:

```text
$ ./scripts/verify-firewall.sh
==================================================
 IPFire verification (GREEN client)
==================================================
[ OK ]  Client has an address in 192.168.1.0/24
[ OK ]  Default gateway is 192.168.1.1
[ OK ]  IPFire GREEN interface answers ping
[ OK ]  WebGUI answers on https://192.168.1.1:444
[ OK ]  Internet reachable by address (8.8.8.8)
[ OK ]  DNS query answered by IPFire (192.168.1.1)
[ OK ]  NTP pool name resolves (0.ca.pool.ntp.org)
[ OK ]  NTP pool server answers ping
--------------------------------------------------
Result: 8 passed, 0 failed
```

In the WebGUI:

- **Network → Domain Name System:** status **Working**, `8.8.8.8` **OK**
- **Firewall → Intrusion Prevention System:** **RUNNING**, memory use about 80 MB, enabled on RED and GREEN
- **Services → Time Server:** synchronised with an NTP pool server

---

## 🔍 How It Works

1. IPFire has two interfaces: **RED** faces the internet and **GREEN** is the trusted LAN. Nothing from RED may start a connection into GREEN by default.
2. The Ubuntu client uses IPFire as its **default gateway** and **DNS server**. IPFire translates (NAT) GREEN traffic to its RED address and tracks each connection (**stateful inspection**).
3. The **IPS** inspects packets on the monitored interfaces against rule sets and blocks traffic that matches an attack signature.
4. The **time server** keeps the firewall's clock correct, which matters for logs and for certificate validation.

More background is in [docs/concepts.md](docs/concepts.md).

---

## 🖼️ Screenshots

| # | Screenshot | File |
|---|------------|------|
| 1 | Network topology | [01-network-diagram.png](screenshots/01-network-diagram.png) |
| 2 | IPFire WebGUI main page, opened from the Ubuntu client | [02-ipfire-dashboard.png](screenshots/02-ipfire-dashboard.png) |
| 3 | Domain Name System page: status Working, `8.8.8.8` OK | [03-ipfire-dns-servers.png](screenshots/03-ipfire-dns-servers.png) |
| 4 | Intrusion Prevention System running on RED and GREEN | [04-ipfire-ips-running.png](screenshots/04-ipfire-ips-running.png) |
| 5 | NTP configuration page and ping tests from the client | [05-ipfire-ntp-and-ping.png](screenshots/05-ipfire-ntp-and-ping.png) |
| 6 | VirtualBox, IPFire VM network settings, Adapter 1 | [06-virtualbox-ipfire-adapter1.png](screenshots/06-virtualbox-ipfire-adapter1.png) |
| 7 | VirtualBox, IPFire VM network settings, Adapter 2 | [07-virtualbox-ipfire-adapter2.png](screenshots/07-virtualbox-ipfire-adapter2.png) |

Sensitive fields (names, IDs, MAC addresses and the upstream network's addresses) are blacked out.

---

## 🔐 Security Notes

- The IPFire **root** and **admin** passwords are placeholders in the docs. Use strong, unique values.
- The WebGUI listens on port `444` over HTTPS with a self-signed certificate. Reach it only from GREEN and never expose it on RED.
- Keep the IPS rule set updated and review its alerts in **Logs → IPS Logs**.
- A second adapter bridged to the same physical network as RED does not isolate GREEN. For real separation use a VirtualBox **Internal Network** for the GREEN adapter.

---

## 📖 References

- IPFire documentation: what is IPFire, installation (VirtualBox, steps 3 to 5), WebGUI login, DNS server, Intrusion Prevention System, NTP (https://www.ipfire.org/docs)
- NTP Pool Project: Canada zone (https://www.ntppool.org/zone/ca)
