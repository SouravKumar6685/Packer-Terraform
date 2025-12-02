variable "project_prefix" {
  description = "Project prefix for tagging resources"
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID where EFS will be created"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs where mount targets will be created"
  type        = list(string)
}

variable "app_sg_id" {
  description = "Security Group ID of the application servers (allowed to mount EFS)"
  type        = string
}