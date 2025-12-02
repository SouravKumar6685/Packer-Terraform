variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_ids" { type = list(string) }
variable "project_prefix" { type = string }

variable "app_port" {
  description = "The port the backend application listens on (e.g., 8080)"
  type        = number
}

variable "enable_https" {
  description = "Enable HTTPS Listener (true/false)"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ACM Certificate ARN for HTTPS (Required if enable_https is true)"
  type        = string
  default     = ""
}