# -----------------------------------------------------------------------------
# 1. IAM ROLE & INSTANCE PROFILE
# -----------------------------------------------------------------------------
resource "aws_iam_role" "app_role" {
  name = "${var.project_prefix}-app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "efs_access" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonElasticFileSystemReadOnlyAccess"
}


resource "aws_iam_instance_profile" "app_profile" {
  name = "${var.project_prefix}-app-profile"
  role = aws_iam_role.app_role.name
}

# -----------------------------------------------------------------------------
# 2. DATA SOURCE (Fallback AMI)
# -----------------------------------------------------------------------------
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# -----------------------------------------------------------------------------
# 3. LAUNCH TEMPLATE
# -----------------------------------------------------------------------------
resource "aws_launch_template" "app" {
  name_prefix   = "${var.project_prefix}-lt-"
  image_id      = var.ami_id != "" ? var.ami_id : data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name != "" ? var.key_name : null

  iam_instance_profile {
    name = aws_iam_instance_profile.app_profile.name
  }

  network_interfaces {
    associate_public_ip_address = false 
    security_groups             = var.security_group_ids 
  }

  # --- SMART USER DATA: Mounts EFS if ID provided ---
  user_data = base64encode(<<-EOF
   #!/bin/bash
    
    # --- EFS MOUNTING WITH RETRY ---
    EFS_ID="${var.efs_id}"
    
    if [ ! -z "$EFS_ID" ]; then
      echo "🔥 EFS Detected: $EFS_ID. Configuring persistence..."
      
      # Prepare mount directory (should be safe to run once)
      mkdir -p /var/lib/jenkins
      
      # RETRY LOOP: We must retry installation AND mounting
      MOUNTED=false
      for i in {1..5}; do
        echo "Attempt $i: Installing EFS Utils and Mounting..."
        
        # 🔥 FIX 1: Install/re-install EFS utils inside the loop (in case DNS was slow)
        dnf install -y amazon-efs-utils
        
        # 🔥 FIX 2: Only proceed if utils install was successful
        if [ $? -eq 0 ]; then
             if mount -t efs -o tls $EFS_ID:/ /var/lib/jenkins; then
                echo "✅ EFS Mounted Successfully."
                MOUNTED=true
                
                # Add to fstab only if mount succeeded
                echo "$EFS_ID:/ /var/lib/jenkins efs _netdev,tls 0 0" >> /etc/fstab
                chown -R jenkins:jenkins /var/lib/jenkins
                break
            fi
        fi

        echo "⚠️ Attempt failed. Retrying in 10s..."
        sleep 10
      done
      
      if [ "$MOUNTED" = false ]; then
        echo "❌ CRITICAL: Failed to mount EFS after 5 attempts."
      fi
    fi

    # --- CLOUDWATCH CONFIGURATION ---
    echo "CloudWatch disabled by configuration."

    # Start Application
    systemctl enable jenkins
    systemctl start jenkins
    EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = { Name = "${var.project_prefix}-app" }
  }

  lifecycle { create_before_destroy = true }
}

# -----------------------------------------------------------------------------
# 4. AUTO SCALING GROUP
# -----------------------------------------------------------------------------
resource "aws_autoscaling_group" "app" {
  name                = "${var.project_prefix}-asg"
  vpc_zone_identifier = var.subnet_ids 
  target_group_arns   = var.target_group_arns
  
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.desired_capacity
  
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"
    preferences { min_healthy_percentage = 50 }
    triggers = ["tag"]
  }

  tag {
    key                 = "Environment"
    value               = "Production"
    propagate_at_launch = true
  }
}

# -----------------------------------------------------------------------------
# 5. SCALING POLICIES
# -----------------------------------------------------------------------------
resource "aws_autoscaling_policy" "cpu_tracking" {
  name                   = "${var.project_prefix}-cpu-policy"
  policy_type            = "TargetTrackingScaling"
  autoscaling_group_name = aws_autoscaling_group.app.name

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = var.target_cpu_utilization
  }
}