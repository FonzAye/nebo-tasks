# Custom nginx AMI (Packer + Ansible + Terraform)

Builds two Amazon Linux 2023 + nginx AMIs with Packer and Ansible (`v1` base, `v2` hardened), then boots a `t3.micro` instance from `v2` using Terraform modules (`network`, `security-groups`, `vms`) and `config/config.json`.

`t3.micro` is used because `aws ec2 describe-instance-types --filters Name=free-tier-eligible,Values=true` returned `t3.micro` on this account. `v1` and `v2` are separate builds from the AL2023 base; `v2` adds nginx security headers, `server_tokens off`, `/health`, and `/etc/ssh/sshd_config.d/00-hardening.conf` (`PasswordAuthentication no`, `PermitRootLogin no`). Only `v2` was booted and verified with Terraform; `v1` was deregistered afterward and `v2` is kept for the autoscaling task.

## Build AMIs

```bash
packer init .
packer validate -var="instance_type=t3.micro" .
packer build -var="app_version=v1" -var="instance_type=t3.micro" .
packer build -var="app_version=v2" -var="instance_type=t3.micro" .
```

## Verify with Terraform

```bash
terraform init
terraform validate
terraform apply \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/nebo_task1.pub"
terraform destroy \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/nebo_task1.pub"
```

## Evidence

Logs from the builds and verification run are in `evidence/`:
- `build-v1.log`, `build-v2.log`: Packer runs
- `plan.txt`: `terraform plan -no-color` (IP and pubkey redacted)
- `ami.txt`: `packer`/`terraform` versions, `describe-images`, `describe-snapshots`, `describe-instances`
- `curl.txt`: `GET /` and `GET /health` responses from `v2`
- `ssh.txt`: `nginx -v`, `uname -r`, and `sudo sshd -T` output
