output "lb_sg_id" {
  description = "Security Group ID of the Load Balancer"
  value       = aws_security_group.lb.id
}

output "app_sg_id" {
  description = "Security Group ID of the Application Servers"
  value       = aws_security_group.app.id
}

output "bastion_sg_id" {
  description = "Security Group ID of the Bastion Host"
  # Safely handle conditional logic
  value       = var.enable_bastion ? aws_security_group.bastion[0].id : ""
}

output "db_sg_id" {
  description = "Security Group ID for Databases"
  value       = aws_security_group.db.id
}