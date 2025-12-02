# -----------------------------------------------------------------------------
# 1. EFS FILE SYSTEM
# The scalable network storage that persists data across instance termination.
# -----------------------------------------------------------------------------
resource "aws_efs_file_system" "main" {
  creation_token = "${var.project_prefix}-efs"
  encrypted      = true
  
  # Performance mode: generalPurpose is best for latency-sensitive apps like Jenkins
  performance_mode = "generalPurpose"
  
  # Throughput mode: bursting accommodates spikes in CI/CD workloads
  throughput_mode  = "bursting"

  tags = {
    Name = "${var.project_prefix}-efs"
  }
}

# -----------------------------------------------------------------------------
# 2. SECURITY GROUP FOR EFS
# Acts as a firewall for the file system.
# -----------------------------------------------------------------------------
resource "aws_security_group" "efs" {
  name        = "${var.project_prefix}-efs-sg"
  description = "Controls access to the EFS File System"
  vpc_id      = var.vpc_id

  # Ingress: Allow NFS traffic (Port 2049) ONLY from the Application Security Group
  ingress {
    description     = "NFS traffic from App Servers"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [var.app_sg_id]
  }

  # Egress: Allow standard outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-efs-sg"
  }
}

# -----------------------------------------------------------------------------
# 3. MOUNT TARGETS
# Creates a network interface in each Private Subnet so EC2 instances can connect.
# -----------------------------------------------------------------------------
resource "aws_efs_mount_target" "main" {
  # Create one mount target per private subnet provided in the list
  count           = length(var.private_subnet_ids)
  
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.private_subnet_ids[count.index]
  security_groups = [aws_security_group.efs.id]
}