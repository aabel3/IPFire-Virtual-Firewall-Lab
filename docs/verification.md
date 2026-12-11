# Verification

| Part | Check |
|------|-------|
| 1 | Client network |
| 2 | WebGUI |
| 3 | DNS |
| 4 | IPS |
| 5 | NTP |
| 6 | Hypervisor |
| 7 | Final checklist |

## Part 1 - Client network

```bash
./scripts/verify-firewall.sh
```

Expected: an address in `192.168.1.0/24`, gateway `192.168.1.1`, IPFire and `8.8.8.8` reachable, `Result: 8 passed, 0 failed`.

## Part 2 - WebGUI

`https://192.168.1.1:444` opens from the client. The main page shows the RED connection **Connected** and GREEN `192.168.1.1/24` ([screenshot 2](../screenshots/02-ipfire-dashboard.png)).

## Part 3 - DNS

**Network → Domain Name System**: status **Working**, `8.8.8.8` status **OK** ([screenshot 3](../screenshots/03-ipfire-dns-servers.png)).

## Part 4 - IPS

**Firewall → Intrusion Prevention System**: **RUNNING**, about 80 MB, enabled on RED and GREEN ([screenshot 4](../screenshots/04-ipfire-ips-running.png)).

## Part 5 - NTP

| Check | Expected |
|-------|----------|
| `ping -c 4 0.ca.pool.ntp.org` from the client | 4 replies, 0% loss |
| Time Server page | NTP enabled with pool servers |
| Clock | IPFire's time matches the host's |

The lab screenshot ([5](../screenshots/05-ipfire-ntp-and-ping.png)) shows the NTP page but the pings failed with a name-resolution error, so repeat this check after fixing the client's DNS (see troubleshooting).

## Part 6 - Hypervisor

Both IPFire adapters are listed under **Settings → Network** ([6](../screenshots/06-virtualbox-ipfire-adapter1.png), [7](../screenshots/07-virtualbox-ipfire-adapter2.png)).

## Part 7 - Final checklist

- [ ] IPFire installed as GREEN + RED
- [ ] Ubuntu client on `192.168.1.0/24`, gateway `192.168.1.1`
- [ ] WebGUI reachable from the client
- [ ] DNS Working, `8.8.8.8` OK
- [ ] IPS RUNNING on RED and GREEN
- [ ] NTP pings succeed and time is synchronised
- [ ] Adapter settings captured
