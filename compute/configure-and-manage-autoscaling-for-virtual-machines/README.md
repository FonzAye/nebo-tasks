# EC2 Auto Scaling Group

Deploys `nginx-asg` (`min=1`, `desired=1`, `max=3`, `t3.micro`) across two public subnets in `eu-central-1` using the hardened nginx AMI (`packer-nginx-v2-*`) and Terraform modules (`network`, `security-groups`, `autoscaling-groups`).

## Scaling policies and schedule

- Scale-out (`StepScaling`): adds 1 instance for `70-85%` average `CPUUtilization` (`metric_interval_upper_bound = 15` above the `70%` threshold) and 2 instances for `>= 85%` (`evaluation_periods = 2`, `period = 60`, `estimated_instance_warmup = 60`). Step scaling ignores the group cooldown and adjusts step size by breach magnitude.
- Scale-in (`SimpleScaling`): removes 1 instance when average `CPUUtilization <= 20%` for 2 consecutive 1-minute periods (`cooldown = 120`). Simple scaling waits for the cooldown window before acting again.
- Scheduled actions: `nginx-asg-business-hours` (`0 9 * * 1-5` UTC) raises `min_size=2` and `desired_capacity=2`; `nginx-asg-off-hours` (`0 18 * * 1-5` UTC) restores `min_size=1` and `desired_capacity=1` so scale-in can run outside business hours.

## Run, test, and clean up

```bash
terraform init
terraform validate
terraform apply \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/id_ed25519.pub"
```

To test scaling, SSH to the running instance and run CPU load (`yes > /dev/null &` for `+1` step at 70-85%, or two workers for `+2` up to `max=3`) for ~3 minutes, then stop it and watch `nginx-asg` scale back down to `1`.

```bash
terraform destroy \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/id_ed25519.pub"
```

## Evidence

AWS Console screenshots in `evidence/` (account IDs redacted to `123456789012`):
- `asg-config.png`: ASG overview and Launch Template (`ami-0c88536aa25d1a754`)
- `asg-policies-schedule.png`: `StepScaling` scale-out and `SimpleScaling` scale-in policies
- `asg-scheduled-actions.png`: policy thresholds and scheduled actions (`business-hours`, `off-hours`)
- `asg-scale-out.png`: ASG at desired capacity `2` during scale-out
- `asg-scale-in.png`: Activity history showing `0 -> 1`, `1 -> 2`, and `2 -> 1`
- `asg-monitoring.png`: CloudWatch ASG metrics (`GroupDesiredCapacity`, `GroupInServiceInstances`, `GroupTotalInstances`)
