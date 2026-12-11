# Setup

| Part | Task |
|------|------|
| 1 | Create the IPFire VM |
| 2 | Install IPFire |
| 3 | Network setup (GREEN + RED) |
| 4 | Connect the Ubuntu client |
| 5 | Open the WebGUI |
| 6 | DNS server |
| 7 | Intrusion Prevention System |
| 8 | Time server |
| 9 | Hypervisor settings screenshot |
| 10 | Testing |

---

## Part 1 - Create the IPFire VM

In VirtualBox create a new VM: type **Linux**, version **Oracle Linux (64-bit)** (the version used in the lab), about **5 GB** of RAM, a virtual disk, and the IPFire ISO in the optical drive. Then open **Settings → Network**:

| Adapter | Setting |
|---------|---------|
| Adapter 1 (RED) | Bridged Adapter, the host's active network card |
| Adapter 2 (GREEN) | Bridged Adapter as in the lab, or **Internal Network** (recommended, name it `green`) |

Give the Ubuntu VM an adapter on the same GREEN network. Use the same network type and name as Adapter 2.

## Part 2 - Install IPFire

Boot the VM and follow the installer: language, accept the licence, **Install**, partitioning (default, erases the virtual disk), keyboard, time zone, hostname `ipfire`, domain `localdomain`, then set the **root** and **admin** passwords (use strong values, not sample ones). Remove the ISO when asked and reboot.

## Part 3 - Network setup (GREEN + RED)

In the setup menu:

1. Choose **Network configuration type** → **GREEN + RED**.
2. **Drivers and card assignments**: assign the first card to RED and the second to GREEN. Check the MAC addresses against the VM's Adapter 1 and Adapter 2.
3. **Address settings → GREEN**: IP `192.168.1.1`, netmask `255.255.255.0`.
4. **Address settings → RED**: choose **DHCP** so the firewall takes an address from the upstream network.
5. Skip the DHCP server unless you want IPFire to address the client. Otherwise set the client's address by hand.
6. Finish and let the services start.

## Part 4 - Connect the Ubuntu client

Set a static address on the Ubuntu VM (Settings → Network, or `nmcli`):

```bash
nmcli con mod "Wired connection 1" ipv4.method manual \
  ipv4.addresses 192.168.1.10/24 ipv4.gateway 192.168.1.1 ipv4.dns 192.168.1.1
nmcli con up "Wired connection 1"
ping -c 2 192.168.1.1
```

## Part 5 - Open the WebGUI

From a browser on the Ubuntu VM go to `https://192.168.1.1:444`, accept the self-signed certificate and log in as `admin`. The main page shows the RED connection and GREEN `192.168.1.1/24` ([screenshot 2](../screenshots/02-ipfire-dashboard.png)).

## Part 6 - DNS server

**Network → Domain Name System**: keep the ISP-assigned servers, add **`8.8.8.8`** (Google) with **Add**, then **Check DNS Servers**. Expected: status **Working** and `8.8.8.8` **OK** ([screenshot 3](../screenshots/03-ipfire-dns-servers.png)). Set the Ubuntu client's DNS to `192.168.1.1` so it uses IPFire's resolver.

## Part 7 - Intrusion Prevention System

**Firewall → Intrusion Prevention System**:

1. Choose a rule **provider** (for example the community ruleset) and apply it so the rules download.
2. In the rule list select the **`web_client`** rules.
3. Tick **Enable Intrusion Prevention System** and **Enabled on RED** and **Enabled on GREEN**. Save.

Expected: **RUNNING** with about 80 MB memory ([screenshot 4](../screenshots/04-ipfire-ips-running.png)). The process ID of the IPS service can be read on **System → System Information** or with `ps aux | grep suricata` in IPFire's shell (lab value: `1903`).

## Part 8 - Time server

**Services → Time Server**: enable synchronisation with an NTP server, choose servers from the Canadian pool zone (`0.ca.pool.ntp.org`, `1.ca.pool.ntp.org`) and save. Verify from the client:

```bash
ping -c 4 0.ca.pool.ntp.org
```

[Screenshot 5](../screenshots/05-ipfire-ntp-and-ping.png) shows the NTP page with the client's ping tests. In the lab run those pings failed with "Temporary failure in name resolution"; see [troubleshooting.md](troubleshooting.md) Part 1.

## Part 9 - Hypervisor settings

In VirtualBox Manager select the IPFire VM and open **Settings → Network** for each adapter ([screenshots 6 and 7](../screenshots/06-virtualbox-ipfire-adapter1.png)).

## Part 10 - Testing

Run [verification.md](verification.md).
