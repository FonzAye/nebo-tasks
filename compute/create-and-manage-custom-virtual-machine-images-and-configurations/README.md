# Custom nginx AMI

Builds an AL2023 + nginx `v1` AMI with Packer and Ansible, reconfigures `v1` into a hardened `v2` AMI (`source_ami_name=packer-nginx-v1-*`, `source_ami_owner=self`, `encrypt_boot = true`, nginx headers, `server_tokens off`, `/health`, `00-hardening.conf` for sshd), and boots a `t3.micro` instance from `v2` using Terraform modules (`network`, `security-groups`, `vms`).

## Build

```bash
packer init .
packer validate -var="instance_type=t3.micro" .
packer build -var="app_version=v1" -var="instance_type=t3.micro" .
packer build -var="app_version=v2" -var="instance_type=t3.micro" \
  -var="source_ami_name=packer-nginx-v1-*" -var="source_ami_owner=self" .
```

## Verify and clean up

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

Screenshots in `evidence/` show the `v1`/`v2` AMIs, `v2` image details (encrypted EBS snapshot, source AMI), running `t3.micro` instance, Packer `v2` build output, and `curl`/`ssh` verification (`v1` and `v2` are deregistered after Task 2 finishes).
