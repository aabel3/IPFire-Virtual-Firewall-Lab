# Troubleshooting

| Part | Problem |
|------|---------|
| 1 | Ping to an NTP server fails with "Temporary failure in name resolution" |
| 2 | WebGUI does not open |
| 3 | RED has no address or no internet |
| 4 | DNS shows "Not validating" |
| 5 | IPS will not start |

## Part 1 - "Temporary failure in name resolution"

The client could not resolve the NTP pool names, so DNS is the problem, not NTP.

1. Check the client uses IPFire for DNS: `resolvectl status` or `cat /etc/resolv.conf` should show `192.168.1.1`.
2. Test by address first: `ping -c 2 8.8.8.8`. If it works, routing and NAT are fine and only DNS is wrong.
3. Test DNS directly: `nslookup 0.ca.pool.ntp.org 192.168.1.1`.
4. On IPFire check **Network → Domain Name System**: the status must be **Working**. Wait a minute after adding servers and press **Check DNS Servers**.
5. Some networks (campus Wi-Fi) block outbound DNS or ICMP. Try a different network or an NTP test that does not rely on ping, such as the Time Server page showing synchronisation.

## Part 2 - WebGUI does not open

Use `https` and port `444`: `https://192.168.1.1:444`. Confirm the client is on `192.168.1.0/24` and can ping `192.168.1.1`. Accept the self-signed certificate warning.

## Part 3 - RED has no address or no internet

Check that Adapter 1 is attached to the host card that is online, and that the card assignments in IPFire match the adapters' MAC addresses. Bridging a Wi-Fi card works only on networks that allow several addresses per client. Some hotspots block it.

## Part 4 - DNS shows "Not validating"

Servers that do not support DNSSEC show this state. Keep only servers that return **OK** and use `8.8.8.8` as the test.

## Part 5 - IPS will not start

Download a rule provider first and select at least one rule category. The IPS needs enough RAM; give the IPFire VM 4 GB or more.
