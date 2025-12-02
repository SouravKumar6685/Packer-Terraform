output "asg_name" {
  value = aws_autoscaling_group.app.name
}

output "asg_arn" {
  value = aws_autoscaling_group.app.arn
}

output "iam_role_arn" {
  value = aws_iam_role.app_role.arn
}