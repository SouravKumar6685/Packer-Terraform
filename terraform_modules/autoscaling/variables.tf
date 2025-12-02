variable "project_prefix" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_ids" { type = list(string) }
variable "target_group_arns" { type = list(string) }

variable "ami_id" {
  description = "The AMI ID to use."
  type        = string
  default     = ""
}

variable "key_name" {
  description = "Key Pair name for SSH access"
  type        = string
  default     = ""
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "min_size" { type = number }
variable "max_size" { type = number }
variable "desired_capacity" { type = number }

variable "target_cpu_utilization" {
  description = "Target CPU % to trigger scaling"
  type        = number
  default     = 70
}

# New Variable for EFS
variable "efs_id" {
  description = "EFS ID for persistence (Optional)"
  type        = string
  default     = ""
}

variable "enable_cloudwatch" {
  description = "Enable CloudWatch Logs & Metrics"
  type        = bool
  default     = false
}
