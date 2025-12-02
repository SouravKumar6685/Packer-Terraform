output "vpc_id" { value = module.networking.vpc_id }
output "efs_id" { value = module.efs.efs_id }
output "certificate_arn" { value = module.acm.certificate_arn }
output "lb_dns" { value = module.load_balancer.load_balancer_dns_name }