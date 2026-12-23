# Task 13: Public DNS administration (Route 53)

Creates a Route 53 public hosted zone (`nebo-p4-13-lab.net`) with `A`, `CNAME`, `MX`, and `TXT` records (alongside AWS-managed `NS` and `SOA` records), and verifies resolution directly against an authoritative Route 53 nameserver using `dig` and `nslookup`.

## Records and TTL strategy

| Record | Type | TTL | Value / purpose |
|---|---|---:|---|
| `nebo-p4-13-lab.net` | `A` | 300 | `203.0.113.10` (RFC 5737 test IP; low TTL for fast changes) |
| `www.nebo-p4-13-lab.net` | `CNAME` | 300 | `nebo-p4-13-lab.net` (alias to apex) |
| `api.nebo-p4-13-lab.net` | `A` | 300 | `198.51.100.20` (RFC 5737 test IP) |
| `nebo-p4-13-lab.net` | `MX` | 3600 | `10 mail.nebo-p4-13-lab.net` (mail routing) |
| `nebo-p4-13-lab.net` | `TXT` | 3600 | SPF policy (`v=spf1 -all`) and verification token |

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p4-13
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
ZONE_NS="$(terraform output -state="$TF_DATA_DIR.tfstate" -json name_servers | jq -r '.[0]')"
dig @"$ZONE_NS" nebo-p4-13-lab.net A +short
nslookup nebo-p4-13-lab.net "$ZONE_NS"
```

Note: No parent domain is registered in this lab account, so queries go directly to the authoritative Route 53 nameservers (no public registrar delegation or global propagation). `A` records use RFC 5737 test IPs (`203.0.113.10`, `198.51.100.20`), and the `MX`/`TXT` (`v=spf1 -all`) entries are documentation-only examples without a live `mail.nebo-p4-13-lab.net` host.

## Cleanup

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Screenshots of DNS zone configuration: [evidence/zone-config.png](evidence/zone-config.png)
- DNS record configurations for each type: [main.tf](main.tf), [evidence/dns-records.png](evidence/dns-records.png)
- Terminal output from dig/nslookup showing successful resolution: [evidence/dig-verification.png](evidence/dig-verification.png)
- NS record showing proper nameserver delegation: [evidence/ns-soa.png](evidence/ns-soa.png)
- SOA record configuration: [evidence/ns-soa.png](evidence/ns-soa.png)
- DNS propagation check results: [evidence/dig-verification.png](evidence/dig-verification.png) (direct authoritative queries across all 4 assigned Route 53 nameservers; no registered parent domain exists in this lab account)
- Documentation of DNS architecture and routing logic: this file
- Short README documenting: DNS structure, record purposes, TTL strategy, and troubleshooting procedures: this file

## Troubleshooting

- Query the authoritative nameserver directly (`dig @<ns> <name> <type> +norecurse`) to isolate delegation issues from local resolver caching.
- Compare `SOA` serials across all 4 Route 53 nameservers to confirm zone sync after record updates.
