variable "vpc_id" {
  description = "The VPC ID where security groups will be created"
  type        = string
}

variable "project_prefix" {
  description = "Prefix for tagging resources (e.g., demo-dev)"
  type        = string
}

# --- Auto-Configured by Python (Intent Based) ---

variable "app_ingress_ports" {
  description = "List of ports to open on App SG (from Load Balancer)"
  type        = list(number)
  # Example: [8080] or [8080, 50000]
}

variable "lb_ingress_ports" {
  description = "List of ports to open on Load Balancer SG (from Internet)"
  type        = list(number)
  # Example: [80, 443]
}

# --- Bastion Configuration ---

variable "enable_bastion" {
  description = "Whether to create a Bastion Security Group"
  type        = bool
  default     = true
}

variable "bastion_allowed_cidr" {
  description = "List of IP CIDRs allowed to SSH into Bastion"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Change this in production!
}