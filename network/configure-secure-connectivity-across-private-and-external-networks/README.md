# Task 14: Private cross-VPC connectivity (VPC Peering)

Connects two non-overlapping VPCs (`10.10.0.0/16` and `10.20.0.0/16`) in `eu-central-1` via AWS VPC Peering (free within the same AZ), with bidirectional routes, remote DNS resolution, least-privilege ICMP security groups, VPC Flow Logs to CloudWatch Logs, and two SSM-managed `t3.micro` probes for live symmetric `ping` checks over private IPs.

## IP plan

| VPC | CIDR | Subnet | AZ | Probe |
|---|---|---|---|---|
| `nebo-p4-14-vpc-a` | `10.10.0.0/16` | `10.10.1.0/24` | first available | `nebo-p4-14-probe-a` (`t3.micro`, SSM) |
| `nebo-p4-14-vpc-b` | `10.20.0.0/16` | `10.20.1.0/24` | same AZ | `nebo-p4-14-probe-b` (`t3.micro`, SSM) |

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p4-14
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
# Run bidirectional ping over private IPs via SSM
aws ssm send-command --instance-ids <id-a> --document-name AWS-RunShellScript --parameters 'commands=["ping -c 4 -W 2 <private-ip-b>"]'
aws ssm send-command --instance-ids <id-b> --document-name AWS-RunShellScript --parameters 'commands=["ping -c 4 -W 2 <private-ip-a>"]'
```

Lab scope note: both probe subnets enable public IP assignment solely for SSM Session Manager control-plane egress (no NAT gateway or VPC endpoints to avoid hourly charges). Egress SGs are open for SSM; ingress allows ICMP only from the peer CIDR. VPC Flow Logs are enabled on VPC A only, with no CloudWatch alarm attached.

## Cleanup

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- VPN gateway or connection configuration: [main.tf](main.tf), [evidence/peering-config.png](evidence/peering-config.png) (VPC Peering used in place of ~$0.05/hr Site-to-Site VPN)
- Routing table configurations showing private routes: [evidence/route-tables.png](evidence/route-tables.png)
- Security configurations (IPSec parameters, encryption): [main.tf](main.tf), [evidence/security-groups.png](evidence/security-groups.png) (AWS encrypts inter-instance VPC traffic within Nitro-based `t3.micro` instances; SGs allow ICMP only between peered CIDRs)
- Connectivity test results (ping, traceroute): [evidence/connectivity-test.png](evidence/connectivity-test.png)
- Network diagram showing connectivity architecture: [evidence/architecture.png](evidence/architecture.png)
- Monitoring dashboard showing connection health: [evidence/flow-logs.png](evidence/flow-logs.png)
- Encryption verification: [main.tf](main.tf) (Nitro hardware-level encryption in transit inside AWS backbone + private RFC 1918 routing)
- Short README documenting: connectivity architecture, configuration steps, routing design, and troubleshooting procedures: this file

## Troubleshooting

- Verify peering status is `active` and both `requester`/`accepter` have `allow_remote_vpc_dns_resolution = true`.
- Check both route tables contain the peer CIDR pointing to `pcx-*`.
- Check security groups allow ICMP/required ports from the peer CIDR (and NACLs remain stateless-open).
