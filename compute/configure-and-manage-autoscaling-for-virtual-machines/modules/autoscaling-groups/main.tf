locals {
  asgs = { for asg in var.asgs : asg.name => asg }
}

resource "aws_key_pair" "asg_key" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.ssh_public_key_path))
}

resource "aws_launch_template" "this" {
  for_each = local.asgs

  name_prefix   = each.value.launch_template_name
  image_id      = var.ami_id
  instance_type = each.value.instance_type
  key_name      = aws_key_pair.asg_key.key_name

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [for sg_name in each.value.security_groups : var.sg_ids_by_name[sg_name]]
  }

  monitoring {
    enabled = true
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = each.value.name
    }
  }
}

resource "aws_autoscaling_group" "this" {
  for_each = local.asgs

  name                      = each.value.name
  min_size                  = each.value.min_size
  max_size                  = each.value.max_size
  desired_capacity          = each.value.desired_capacity
  health_check_type         = "EC2"
  health_check_grace_period = each.value.health_check_grace_period
  default_cooldown          = each.value.default_cooldown
  force_delete              = true
  vpc_zone_identifier       = [for s in each.value.subnets : var.subnets[s]]
  enabled_metrics           = ["GroupDesiredCapacity", "GroupInServiceInstances", "GroupTotalInstances"]

  launch_template {
    id      = aws_launch_template.this[each.key].id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [desired_capacity, min_size]
  }
}

# Step scaling for fast scale-out on high CPU
resource "aws_autoscaling_policy" "scale_out" {
  for_each = local.asgs

  name                      = "${each.key}-scale-out"
  autoscaling_group_name    = aws_autoscaling_group.this[each.key].name
  adjustment_type           = "ChangeInCapacity"
  policy_type               = "StepScaling"
  estimated_instance_warmup = 60

  step_adjustment {
    scaling_adjustment          = 1
    metric_interval_lower_bound = 0
    metric_interval_upper_bound = 15
  }

  step_adjustment {
    scaling_adjustment          = 2
    metric_interval_lower_bound = 15
  }
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  for_each = local.asgs

  alarm_name          = "${each.key}-high-cpu"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = each.value.scale_out_threshold
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.this[each.key].name
  }

  alarm_actions = [aws_autoscaling_policy.scale_out[each.key].arn]
}

# Simple scaling for conservative scale-in on low CPU
resource "aws_autoscaling_policy" "scale_in" {
  for_each = local.asgs

  name                   = "${each.key}-scale-in"
  autoscaling_group_name = aws_autoscaling_group.this[each.key].name
  adjustment_type        = "ChangeInCapacity"
  policy_type            = "SimpleScaling"
  scaling_adjustment     = -1
  cooldown               = 120
}

resource "aws_cloudwatch_metric_alarm" "low_cpu" {
  for_each = local.asgs

  alarm_name          = "${each.key}-low-cpu"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = each.value.scale_in_threshold
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.this[each.key].name
  }

  alarm_actions = [aws_autoscaling_policy.scale_in[each.key].arn]
}

# Scheduled weekday business-hours scale-up and off-hours scale-down
resource "aws_autoscaling_schedule" "business_hours" {
  for_each = local.asgs

  scheduled_action_name  = "${each.key}-business-hours"
  autoscaling_group_name = aws_autoscaling_group.this[each.key].name
  min_size               = each.value.schedule_min_size
  max_size               = each.value.max_size
  desired_capacity       = each.value.schedule_desired_capacity
  recurrence             = each.value.schedule_recurrence
  time_zone              = "UTC"
}

resource "aws_autoscaling_schedule" "off_hours" {
  for_each = local.asgs

  scheduled_action_name  = "${each.key}-off-hours"
  autoscaling_group_name = aws_autoscaling_group.this[each.key].name
  min_size               = each.value.offhours_min_size
  max_size               = each.value.max_size
  desired_capacity       = each.value.offhours_desired_capacity
  recurrence             = each.value.offhours_recurrence
  time_zone              = "UTC"
}
