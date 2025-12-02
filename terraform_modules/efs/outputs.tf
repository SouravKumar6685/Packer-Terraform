output "efs_id" {
  description = "The ID of the EFS File System"
  value       = aws_efs_file_system.main.id
}

output "efs_dns_name" {
  description = "The DNS name of the EFS File System"
  value       = aws_efs_file_system.main.dns_name
}