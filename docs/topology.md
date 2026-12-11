# Topology

![Topology](../screenshots/01-network-diagram.png)

## Devices

| Device | Type | Role | Network |
|--------|------|------|---------|
| IPFire VM (`Abel_IPFire`) | VirtualBox VM, 5180 MB RAM | Firewall, DNS, IPS, time server | Adapter 1 = RED, Adapter 2 = GREEN |
| Ubuntu VM (`Abel_UbuntuA`) | VirtualBox VM | Client on the protected network | GREEN |
| Windows host | Physical PC | Runs VirtualBox and provides the internet connection | Wi-Fi |

## Addressing

| Interface | Address | Method |
|-----------|---------|--------|
| IPFire GREEN | `192.168.1.1/24` | static |
| IPFire RED | from the upstream network | DHCP |
| Ubuntu client | `192.168.1.x/24`, gateway and DNS `192.168.1.1` | static or IPFire DHCP |

The assignment diagram uses `192.168.XX.1/24` for GREEN and a fixed `172.16.100.x` RED network. The lab used `XX = 1` and a DHCP address on RED.

## VirtualBox adapters

| Adapter | Zone | Attached to (in the lab) |
|---------|------|--------------------------|
| Adapter 1 | RED | Bridged Adapter, host Wi-Fi card |
| Adapter 2 | GREEN | Bridged Adapter, host Wi-Fi card |

See [screenshots 6 and 7](../screenshots/06-virtualbox-ipfire-adapter1.png). Bridging both adapters to the same card follows the assignment diagram, but it puts GREEN on the same physical segment as RED. An **Internal Network** for Adapter 2 (with the Ubuntu VM on the same internal network name) keeps GREEN private.

## Ports

| Port | Service | Reachable from |
|------|---------|----------------|
| `444/tcp` | IPFire WebGUI (HTTPS) | GREEN only |
| `53/udp,tcp` | DNS (IPFire resolver) | GREEN |
| `123/udp` | NTP | to the internet from RED |
