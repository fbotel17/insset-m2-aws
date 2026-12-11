######################################################################
# L'accueil : tout ce qui concerne l'ALB
#
#   visiteurs --:80--->  ALB --> serveurs:8080   (le site)
#   toi       --:8080--> ALB --> serveurs:19999  (Netdata)
######################################################################

resource "aws_lb" "public" {
  name               = "${var.app_name}-alb-public"
  load_balancer_type = "application"
  subnets            = module.discovery.public_subnets
  security_groups    = [aws_security_group.alb.id]
  tags               = { Tier = "public" }
}

# --- Le site ----------------------------------------------------------

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.public.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.http.arn
  }
}

resource "aws_lb_target_group" "http" {
  name     = "${var.app_name}-http"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = module.discovery.vpc_id
}

# --- Netdata ----------------------------------------------------------

resource "aws_lb_listener" "monitoring" {
  load_balancer_arn = aws_lb.public.arn
  port              = 8080
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.monitoring.arn
  }
}

resource "aws_lb_target_group" "monitoring" {
  name     = "${var.app_name}-monitoring"
  port     = 19999
  protocol = "HTTP"
  vpc_id   = module.discovery.vpc_id
}

# --- Pare-feu de l'ALB ------------------------------------------------

resource "aws_security_group" "alb" {
  name   = "${var.app_name}-alb"
  vpc_id = module.discovery.vpc_id
  tags   = { Name = "${var.app_name}-alb" }
}

# Entrée : le site, ouvert à tous
resource "aws_security_group_rule" "alb_in" {
  type              = "ingress"
  security_group_id = aws_security_group.alb.id
  protocol          = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_blocks       = ["0.0.0.0/0"]
}

# Entrée : Netdata, limité à ton réseau
resource "aws_security_group_rule" "alb_monitoring_in" {
  type              = "ingress"
  security_group_id = aws_security_group.alb.id
  protocol          = "tcp"
  from_port         = 8080
  to_port           = 8080
  cidr_blocks       = [var.monitoring_cidr]
}

# Sortie : vers le site sur les serveurs
resource "aws_security_group_rule" "alb_out" {
  type              = "egress"
  security_group_id = aws_security_group.alb.id
  protocol          = "tcp"
  from_port         = 8080
  to_port           = 8080
  cidr_blocks       = [module.discovery.vpc_cidr]
}

# Sortie : vers Netdata sur les serveurs
resource "aws_security_group_rule" "alb_monitoring_out" {
  type              = "egress"
  security_group_id = aws_security_group.alb.id
  protocol          = "tcp"
  from_port         = 19999
  to_port           = 19999
  cidr_blocks       = [module.discovery.vpc_cidr]
}
