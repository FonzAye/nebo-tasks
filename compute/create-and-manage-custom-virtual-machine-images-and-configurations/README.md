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

Packer and Terraform run as `support-agent`; console screenshots are captured under the read-only federated `fonz-devops` session. `t1-01` through `t1-05` were captured from the initial `v1 -> v2` build (`ami-02d01236602c3586a -> ami-080bdc939e492679a`, also used by Task 2); `t1-06` through `t1-08` were captured on a second verification build (`ami-0f8b365fec79e2fce -> ami-0b7c77d701f6cb757`) to show the `v1 -> v2` source chain, instance-to-AMI link, and final `deregister-image` cleanup:
- [t1-01-ami-list.png](evidence/t1-01-ami-list.png): `v1` and `v2` AMIs in EC2
- [t1-02-ami-v2-details.png](evidence/t1-02-ami-v2-details.png): `v2` AMI details and encrypted EBS snapshot
- [t1-03-instance-details.png](evidence/t1-03-instance-details.png): running `web` `t3.micro` instance
- [t1-04-packer-v2-build.png](evidence/t1-04-packer-v2-build.png): Packer `v2` build completion and tags
- [t1-05-curl-ssh.png](evidence/t1-05-curl-ssh.png): `curl -i` headers, `/health` 200, `nginx -v`, and `sshd -T`
- [t1-06-instance-ami.png](evidence/t1-06-instance-ami.png): instance Details showing `AMI ID` and `AMI name`
- [t1-07-packer-v2-source.png](evidence/t1-07-packer-v2-source.png): Packer `v2` build picking up `Found Image ID` (`v1`)
- [t1-08-ami-cleanup.png](evidence/t1-08-ami-cleanup.png): `deregister-image`, `delete-snapshot`, and empty `describe-images`
