# Custom nginx AMI with Packer, Ansible, and Terraform

Builds a custom Amazon Linux 2023 AMI with nginx using Packer and Ansible, reconfigures it from `v1` to a hardened `v2` image, and launches a `t3.micro` EC2 instance into a dedicated VPC using Terraform modules (`modules/network`, `modules/security-groups`, `modules/vms`) driven by `config/config.json`.

Note: `t3.micro` is used instead of `t2.micro` because `t3.micro` is the free-tier eligible x86_64 micro type returned in `eu-central-1`.

## What changed from v1 to v2

- `v1` (`packer-nginx-v1-1796126952`): Amazon Linux 2023 with `nginx` installed and serving the `v1` index page (`ansible/vars/v1.yml`).
- `v2` (`packer-nginx-v2-1796127346`): enables `nginx_hardening` and `ssh_hardening` (`ansible/vars/v2.yml`):
  - `nginx`: `server_tokens off`, `client_max_body_size 1m`, `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`, and a `/health` endpoint returning `200 ok`.
  - SSH: `/etc/ssh/sshd_config.d/00-hardening.conf` setting `PasswordAuthentication no` and `PermitRootLogin no` (validated with `sshd -t`).
- Observable diff: `v1` serves `<h1>nginx v1</h1>` with `Server: nginx/1.x` and no `/health` route; `v2` serves `<h1>nginx v2</h1>`, `Server: nginx`, security headers, and `/health`.

## Build and verify

Run from this folder (`AWS_PROFILE=support-agent` in `eu-central-1`):

```bash
packer init .
packer fmt .
packer validate -var="instance_type=t3.micro" .
packer build -var="app_version=v1" -var="instance_type=t3.micro" .
packer build -var="app_version=v2" -var="instance_type=t3.micro" .
```

First AL2023 build takes ~6-7 minutes; Terraform apply takes ~1 minute plus ~20-30 seconds for nginx to respond. `data "aws_ami" "nginx"` resolves the latest `packer-nginx-v2-*` AMI in the active account and region automatically (account/region-specific, e.g., `ami-08c971270362190ba` in this run).

```bash
terraform init
terraform validate
terraform apply \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/nebo_task1.pub"
```

## Evidence

- `evidence/build-v1.log`, `evidence/build-v2.log`: `packer build` output for `v1` and `v2` (IPs and local paths redacted).
- `evidence/ami.txt`: `packer version`, `terraform version`, region, `aws ec2 describe-images`, and `aws ec2 describe-instances` output.
- `evidence/plan.txt`: `terraform plan -no-color` output (IP and public key redacted).
- `evidence/curl.txt`: `terraform output`, `curl -i http://<ip>/`, and `curl -i http://<ip>/health`.
- `evidence/ssh.txt`: `nginx -v`, `uname -r`, and `sudo sshd -T` checks over SSH.

## Cleanup and retention

```bash
terraform destroy \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/nebo_task1.pub"
```

- `v1` AMI and its snapshot were deregistered and deleted after verification.
- `v2` AMI (`packer-nginx-v2-1796127346`, `ami-08c971270362190ba`) and its 8 GB snapshot (`snap-0039016a4e5dc19a1`) are kept temporarily for the next autoscaling task, then will be deleted with `aws ec2 deregister-image` and `aws ec2 delete-snapshot`.
