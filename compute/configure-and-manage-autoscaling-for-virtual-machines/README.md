# EC2 Auto Scaling Group

Deploys `nginx-asg` (`min=1`, `desired=1`, `max=3`, `t3.micro`) across two public subnets in `eu-central-1` using the hardened nginx AMI (`packer-nginx-v2-*`) and Terraform modules (`network`, `security-groups`, `autoscaling-groups`).

## Scaling policies and schedule

- Scale-out (`StepScaling`): adds 1 instance for `70-85%` average `CPUUtilization` (`metric_interval_upper_bound = 15` above the `70%` threshold) and 2 instances for `>= 85%` (`evaluation_periods = 2`, `period = 60`, `estimated_instance_warmup = 60`). Step scaling ignores the group cooldown and adjusts step size by breach magnitude.
- Scale-in (`SimpleScaling`): removes 1 instance when average `CPUUtilization <= 20%` for 2 consecutive 1-minute periods (`cooldown = 120`). Simple scaling waits for the cooldown window before acting again.
- Scheduled actions: `nginx-asg-business-hours` (`0 9 * * 1-5` UTC) raises `min_size=2` and `desired_capacity=2`; `nginx-asg-off-hours` (`0 18 * * 1-5` UTC) restores `min_size=1` and `desired_capacity=1` so scale-in can run outside business hours.
- Health checks: the ASG uses `EC2` health checks with a `60s` grace period (no ALB is attached in this lab).

## Run, test, and clean up

```bash
terraform init
terraform validate
terraform apply \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/id_ed25519.pub"
```

To test scaling, SSH to the running instance and run CPU load (`yes > /dev/null &` for `+1` step at 70-85%, or two workers for `+2` up to `max=3`), then stop it and watch `nginx-asg` scale back down. `lifecycle { ignore_changes = [desired_capacity, min_size] }` prevents `terraform apply` from resetting dynamic or scheduled capacity after deployment.

```bash
terraform destroy \
  -var="allowed_cidr=$(curl -s https://checkip.amazonaws.com)/32" \
  -var="ssh_public_key_path=$HOME/.ssh/id_ed25519.pub"
```

## Evidence

Terraform runs as `support-agent`; console screenshots are captured under the read-only federated `fonz-devops` session. During verification, CPU load started at 16:20 (`t2-05`), re-triggered `nginx-asg-high-cpu` at 18:02 after the 18:00 `off-hours` schedule (`1 -> 3`), and scaled in (`3 -> 2`) at 19:29 after stopping load. Screenshots in `evidence/`:
- [t2-01-asg-details.png](evidence/t2-01-asg-details.png): ASG overview, Launch Template (`ami-080bdc939e492679a`), and subnets
- [t2-02-launch-template.png](evidence/t2-02-launch-template.png): Launch Template details
- [t2-03-policies.png](evidence/t2-03-policies.png): `StepScaling` scale-out and `SimpleScaling` scale-in policies
- [t2-04-scheduled-actions.png](evidence/t2-04-scheduled-actions.png): policy thresholds and scheduled actions (`business-hours`, `off-hours`)
- [t2-05-ssh-load.png](evidence/t2-05-ssh-load.png): SSH `top` output showing 100% CPU load (`yes > /dev/null`)
- [t2-06-scale-out-activity.png](evidence/t2-06-scale-out-activity.png): Activity history showing `nginx-asg-high-cpu` triggering `1 -> 3`
- [t2-07-instances-3.png](evidence/t2-07-instances-3.png): 3 running `t3.micro` instances across `eu-central-1a` and `1b`
- [t2-08-alarm-low-cpu.png](evidence/t2-08-alarm-low-cpu.png): CloudWatch `nginx-asg-low-cpu` alarm (`In alarm`) and `CPUUtilization` graph
- [t2-09-scale-in-activity.png](evidence/t2-09-scale-in-activity.png): Activity history showing `nginx-asg-low-cpu` triggering `3 -> 2`
- [t2-10-monitoring.png](evidence/t2-10-monitoring.png): CloudWatch ASG capacity metrics (`GroupDesiredCapacity`, `GroupInServiceInstances`, `GroupTotalInstances`; other panels show no data because only those three metrics are enabled)
