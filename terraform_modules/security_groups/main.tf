# -----------------------------------------------------------------------------
# 1. LOAD BALANCER SECURITY GROUP
# Description: Public facing, allows traffic from Internet (0.0.0.0/0)
# -----------------------------------------------------------------------------
resource "aws_security_group" "lb" {
  name        = "${var.project_prefix}-lb-sg"
  description = "Controls access to the Load Balancer"
  vpc_id      = var.vpc_id

  # Dynamic Loop for Ports (e.g., 80, 443) provided by Python
  dynamic "ingress" {
    for_each = var.lb_ingress_ports
    content {
      description = "Allow public traffic on port ${ingress.value}"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  # Outbound: Allow everything
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-lb-sg"
  }
}

# -----------------------------------------------------------------------------
# 2. BASTION SECURITY GROUP (Conditional)
# Description: Allows SSH only from specific Admin IPs
# -----------------------------------------------------------------------------
resource "aws_security_group" "bastion" {
  count       = var.enable_bastion ? 1 : 0
  name        = "${var.project_prefix}-bastion-sg"
  description = "Controls SSH access to Bastion Host"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from Admin IPs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.bastion_allowed_cidr
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-bastion-sg"
  }
}

# -----------------------------------------------------------------------------
# 3. APPLICATION SECURITY GROUP (The Secure Zone)
# Description: Private, ONLY accepts traffic from LB or Bastion.
# -----------------------------------------------------------------------------
resource "aws_security_group" "app" {
  name        = "${var.project_prefix}-app-sg"
  description = "Controls access to the Application Servers"
  vpc_id      = var.vpc_id

  # Rule A: Allow traffic from Load Balancer
  # (Crucial: Uses security_groups ID, not CIDR)
  dynamic "ingress" {
    for_each = var.app_ingress_ports
    content {
      description     = "Allow traffic from LB on port ${ingress.value}"
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.lb.id]
    }
  }

  # Rule B: Allow SSH from Bastion (if enabled)
  dynamic "ingress" {
    for_each = var.enable_bastion ? [1] : []
    content {
      description     = "SSH from Bastion Host"
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion[0].id]
    }
  }

  # Outbound: Allow everything (needed for yum update, downloading code, etc.)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-app-sg"
  }
}

# -----------------------------------------------------------------------------
# 4. DATABASE SECURITY GROUP (Optional/Bonus)
# Description: Accepts traffic ONLY from App SG
# -----------------------------------------------------------------------------
resource "aws_security_group" "db" {
  name        = "${var.project_prefix}-db-sg"
  description = "Controls access to Database"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL/MySQL from App SG"
    from_port       = 5432 # Default PG, usually overridden or generic
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "${var.project_prefix}-db-sg"
  }
}