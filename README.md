# SSH BruteForce ELK

Detect an internal SSH brute-force attack on Linux with **Filebeat -> Elasticsearch -> Kibana Security**.
Based on Samaan Ibrahim's Medium article *Potential Internal Linux SSH Brute Force Detected with Elasticsearch*.

```
Windows/Kali (attacker) --ssh x3+--> Linux VM (sshd + Filebeat) --> Elasticsearch --> Kibana alert
```

Rule: **every 60s, if one source IP has >= 3 failed SSH logins, raise an alert.**

## Layout
| Folder | Where it runs | Purpose |
|---|---|---|
| `01-elk` | ELK host (Docker) | Elasticsearch + Kibana 9.4.0 |
| `02-filebeat` | Linux VM (SSH target) | Install + configure Filebeat (system, apache modules) |
| `03-rule` | anywhere with Kibana access | Create the threshold detection rule |
| `04-simulate` | attacker + anywhere | Generate failures, verify results |

## Run (in order)
```bash
cp .env.example .env && nano .env   # set ELK_HOST, ES_URL, KIBANA_URL, passwords, TARGET_IP

# 1. ELK host
make elk-up          # Kibana: http://<ELK_HOST>:5601 (user: elastic)

# 2. Linux VM (copy the project here with the same .env)
make filebeat        # install, configure, setup, test output

# 3. Rule
make rule            # or inspect in Kibana > Security > Rules

# 4. Attack. Windows: 04-simulate\attack-windows.cmd ; Linux/Kali:
make attack          # needs sshpass

# 5. Verify
make verify
```
Alert: **Kibana -> Security -> Alerts** (rule runs each minute, allow 1-2 min).
Raw events: **Discover** -> data view `filebeat-*`, query
`event.category:authentication and event.outcome:failure`

## Notes
- VMs must reach each other (bridged or host-only); open 9200 and 5601 on the ELK host.
- Minimal Ubuntu may lack `/var/log/auth.log`; the install script adds `rsyslog`. On RHEL-family use `/var/log/secure*` in `02-filebeat/system.yml`.
- Elasticsearch needs `sudo sysctl -w vm.max_map_count=262144` on the host.
- If you attack from the same IP as an allowed admin, the alert still groups by `source.ip`.
- Lab uses HTTP and the `elastic` superuser; use TLS and a dedicated Filebeat user in production.
- Only attack machines you own.
