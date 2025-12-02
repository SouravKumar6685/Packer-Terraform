# -----------------------------------------------------------------------------
# 1. APPLICATION LOAD BALANCER (ALB)
# The entry point for all internet traffic, placed in public subnets.
# -----------------------------------------------------------------------------
resource "aws_lb" "main" {
  name                = "${var.project_prefix}-alb"
  internal            = false
  load_balancer_type  = "application"
  # FIX: Use LB SG to allow public traffic
  security_groups     = var.security_group_ids 
  # FIX: Use Public Subnets
  subnets             = var.subnet_ids 

  enable_deletion_protection = false

  tags = {
    Name = "${var.project_prefix}-alb"
  }
}

# -----------------------------------------------------------------------------
# 2. TARGET GROUP (The Bridge)
# Connects LB to the Backend EC2s (ASG) on the specific application port.
# -----------------------------------------------------------------------------
resource "aws_lb_target_group" "app" {
  name        = "${var.project_prefix}-tg"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance" # Targetting EC2 instances

  # Smart Health Check (Example: Jenkins needs /login, others use /)
  health_check {
    enabled             = true
    path                = var.app_port == 8080 ? "/login" : "/"
    port                = "traffic-port" # Health check on the port receiving traffic
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }
}

# -----------------------------------------------------------------------------
# 3. LISTENERS (The Receptionist)
# -----------------------------------------------------------------------------

# ... (ALB and Target Group remain same) ...

# Listener A: HTTP (Port 80)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    # If HTTPS is enabled, redirect; otherwise forward
    type             = false ? "redirect" : "forward"
    target_group_arn = aws_lb_target_group.app.arn

  }
}

