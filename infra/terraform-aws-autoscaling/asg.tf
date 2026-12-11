######################################################################
# Les serveurs : leur modèle, leur nombre et leur pare-feu
######################################################################

# Le modèle d'un serveur : notre AMI
resource "aws_launch_template" "web" {
  name_prefix            = "${var.app_name}-lt-"
  image_id               = module.discovery.images_id[0]
  instance_type          = "t2.micro"
  vpc_security_group_ids = [aws_security_group.asg.id]
}

# Le groupe : 1 à 2 serveurs, dans les sous-réseaux privés
resource "aws_autoscaling_group" "web" {
  name                = var.app_name
  min_size            = 1
  max_size            = 2
  vpc_zone_identifier = module.discovery.private_subnets
  target_group_arns   = [aws_lb_target_group.http.arn, aws_lb_target_group.monitoring.arn]

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = var.app_name
    propagate_at_launch = true
  }
}

# --- Ajouter ou retirer un serveur (déclenché par monitoring.tf) ------

resource "aws_autoscaling_policy" "scale_out" {
  name                   = "${var.app_name}-scale-out"
  autoscaling_group_name = aws_autoscaling_group.web.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1
}

resource "aws_autoscaling_policy" "scale_in" {
  name                   = "${var.app_name}-scale-in"
  autoscaling_group_name = aws_autoscaling_group.web.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1
}

# --- Pare-feu des serveurs : seul l'ALB peut entrer -------------------

resource "aws_security_group" "asg" {
  name   = var.app_name
  vpc_id = module.discovery.vpc_id
  tags   = { Name = var.app_name }
}

# Le site
resource "aws_security_group_rule" "asg_in" {
  type                     = "ingress"
  security_group_id        = aws_security_group.asg.id
  protocol                 = "tcp"
  from_port                = 8080
  to_port                  = 8080
  source_security_group_id = aws_security_group.alb.id
}

# Netdata
resource "aws_security_group_rule" "asg_monitoring_in" {
  type                     = "ingress"
  security_group_id        = aws_security_group.asg.id
  protocol                 = "tcp"
  from_port                = 19999
  to_port                  = 19999
  source_security_group_id = aws_security_group.alb.id
}
