aws_region = "us-east-1"

networking_environment = "dev"
networking_project_prefix = "testing-sourav"
networking_vpc_cidr = "10.0.0.0/16"
networking_availability_zones = ["us-east-1a", "us-east-1b"]
networking_public_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
networking_private_subnets = ["10.0.10.0/24", "10.0.20.0/24"]
networking_database_subnets = []
networking_enable_nat_gateway = true
networking_single_nat_gateway = true
networking_enable_vpn_gateway = false
networking_enable_flow_logs = false
networking_enable_s3_endpoint = true


security_groups_app_ingress_ports = [8080, 50000]
security_groups_lb_ingress_ports = [80, 443]
security_groups_enable_bastion = true
security_groups_bastion_allowed_cidr = ["0.0.0.0/0"]

acm_domain_name = "jenkins.souravporfolio.online"
acm_alternative_names = []

load_balancer_app_port = 8080
load_balancer_enable_https = false

autoscaling_ami_id = "ami-0440e952cf3e602d1"
autoscaling_instance_type = "t3.micro"
autoscaling_key_name = "hey-new"
autoscaling_min_size = 1
autoscaling_max_size = 4
autoscaling_desired_capacity = 1
autoscaling_target_cpu_utilization = 70
