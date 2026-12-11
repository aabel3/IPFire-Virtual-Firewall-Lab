# Concepts

| Part | Topic |
|------|-------|
| 1 | IPFire and zones |
| 2 | Stateful inspection and NAT |
| 3 | Intrusion Prevention System and `web_client` rules |
| 4 | DNS on the firewall |
| 5 | NTP |

## Part 1 - IPFire and zones

IPFire is an open-source firewall distribution. It colours its networks:

| Zone | Meaning | In this lab |
|------|---------|-------------|
| RED | Untrusted: the internet | Adapter 1 |
| GREEN | Trusted LAN | Adapter 2 and the Ubuntu client |
| ORANGE | DMZ for public servers | not used |
| BLUE | Wireless clients | not used |

A **GREEN + RED** install is the simplest layout: one protected network behind one uplink.

## Part 2 - Stateful inspection and NAT

A stateful firewall remembers each connection that a GREEN host opens and lets the replies back in. Traffic that nobody asked for, arriving on RED, is dropped. IPFire also does **NAT**: every GREEN host shares the RED address when it talks to the internet.

## Part 3 - Intrusion Prevention System and `web_client` rules

The IPS compares packet contents with **rule signatures** from a provider and drops traffic that matches a known attack. Rules are grouped in categories. The **`web_client`** category contains signatures for attacks aimed at **web clients** such as browsers, for example a malicious web server sending an exploit in its response.

| Side | What the rule sees |
|------|--------------------|
| GREEN | The client's requests leaving, so connections to known malicious sites and suspicious client behaviour |
| RED | The server responses coming in, so exploit content sent back to the browser |

Because replies to a GREEN client's own requests arrive on RED, enabling the IPS on **both** interfaces covers both directions of the conversation.

The IPS service is memory-hungry (about **80 MB** in the lab with the rules loaded). The WebGUI shows **RUNNING** and the memory use.

## Part 4 - DNS on the firewall

IPFire runs a DNS resolver, so clients ask the firewall (`192.168.1.1`) instead of the internet. The DNS page lists the upstream servers and their status (**OK** or **Not validating**). Adding `8.8.8.8` and seeing **OK** proves the firewall can reach and validate answers from an external resolver.

## Part 5 - NTP

NTP keeps clocks correct. A firewall needs an accurate clock for log correlation and for TLS certificate checks. The **NTP Pool Project** provides volunteer servers by country, for example `ca.pool.ntp.org` for Canada.
