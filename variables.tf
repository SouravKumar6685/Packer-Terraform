variable "aws_region" { default = "us-east-1" }

# --- networking ---
variable "networking_environment" {
  description = "Environment Name (dev/prod)"
  type        = string
  default     = "dev"
}
variable "networking_project_prefix" {
  description = "Resource Tag Prefix"
  type        = string
  default     = "testing-sourav"
}
variable "networking_vpc_cidr" {
  description = "VPC CIDR Block"
  type        = string
  default     = "10.0.0.0/16"
}
variable "networking_availability_zones" {
  description = "List of AZs"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}
variable "networking_public_subnets" {
  description = "Public Subnet CIDRs"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}
variable "networking_private_subnets" {
  description = "Private App Subnet CIDRs"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}
variable "networking_database_subnets" {
  description = "Database Subnet CIDRs"
  type        = list(string)
  default     = []
}
variable "networking_enable_nat_gateway" {
  description = "Enable NAT Gateway for Private Subnets?"
  type        = bool
  default     = true
}
variable "networking_single_nat_gateway" {
  description = "Use Single NAT GW (Save Cost)?"
  type        = bool
  default     = true
}
variable "networking_enable_vpn_gateway" {
  description = "Enable VPN Gateway?"
  type        = bool
  default     = false
}
variable "networking_enable_flow_logs" {
  description = "Enable VPC Flow Logs?"
  type        = bool
  default     = false
}
variable "networking_enable_s3_endpoint" {
  description = "Create S3 VPC Endpoint?"
  type        = bool
  default     = true
}

# --- efs ---

# --- security_groups ---
variable "security_groups_app_ingress_ports" {
  description = "Auto-calculated App Ports"
  type        = list(string)
  default     = [8080, 50000]
}
variable "security_groups_lb_ingress_ports" {
  description = "Auto-calculated LB Ports"
  type        = list(string)
  default     = [80, 443]
}
variable "security_groups_enable_bastion" {
  description = "Enable Bastion Access?"
  type        = bool
  default     = true
}
variable "security_groups_bastion_allowed_cidr" {
  description = "Admin IP for SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# --- acm ---
variable "acm_domain_name" {
  description = "Primary Domain (e.g., api.mysite.com or jenkins.mysite.com)"
  type        = string
  default     = "jenkins.souravporfolio.online"
}
variable "acm_alternative_names" {
  description = "List of alternative domains (Subject Alternative Names)"
  type        = list(string)
  default     = []
}

# --- load_balancer ---
variable "load_balancer_app_port" {
  description = "Backend App Port (Auto-filled by Python)"
  type        = number
  default     = 8080
}
variable "load_balancer_enable_https" {
  description = "Enable HTTPS?"
  type        = bool
  default     = false
}

# --- autoscaling ---
variable "autoscaling_ami_id" {
  description = "Packer Golden AMI ID (Leave blank to use Amazon Linux 2)"
  type        = string
  default     = "ami-0440e952cf3e602d1"
}
variable "autoscaling_instance_type" {
  description = "Instance Size"
  type        = string
  default     = "t3.micro"
}
variable "autoscaling_key_name" {
  description = "Name of existing EC2 Key Pair (e.g. my-key)"
  type        = string
  default     = "hey-new"
}
variable "autoscaling_min_size" {
  description = "Minimum Servers"
  type        = number
  default     = 1
}
variable "autoscaling_max_size" {
  description = "Maximum Servers"
  type        = number
  default     = 4
}
variable "autoscaling_desired_capacity" {
  description = "Desired Capacity"
  type        = number
  default     = 1
}
variable "autoscaling_target_cpu_utilization" {
  description = "Scale up if CPU > X%"
  type        = number
  default     = 70
}