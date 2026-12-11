######################################################################
# La surveillance : quand faut-il changer le nombre de serveurs ?
######################################################################

# Processeur au-dessus de 30 % pendant 5 minutes : +1 serveur
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.app_name}-cpu-high"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 30
  period              = 300
  evaluation_periods  = 1
  dimensions          = { AutoScalingGroupName = aws_autoscaling_group.web.name }
  alarm_actions       = [aws_autoscaling_policy.scale_out.arn]
}

# Processeur en dessous de 10 % pendant 5 minutes : -1 serveur
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.app_name}-cpu-low"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  comparison_operator = "LessThanThreshold"
  threshold           = 10
  period              = 300
  evaluation_periods  = 1
  dimensions          = { AutoScalingGroupName = aws_autoscaling_group.web.name }
  alarm_actions       = [aws_autoscaling_policy.scale_in.arn]
}
