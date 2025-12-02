output "load_balancer_dns_name" {
  description = "The DNS name of the load balancer"
  value       = aws_lb.main.dns_name
}

output "load_balancer_zone_id" {
  description = "The Zone ID of the load balancer (Used for Route 53 A-records)"
  value       = aws_lb.main.zone_id
}

output "target_group_arns" {
  description = "List of Target Group ARNs (Used by ASG to register instances)"
  value       = [aws_lb_target_group.app.arn]
}