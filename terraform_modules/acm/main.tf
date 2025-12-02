# -----------------------------------------------------------------------------
# 1. ACM CERTIFICATE REQUEST
# -----------------------------------------------------------------------------
resource "aws_acm_certificate" "main" {
  domain_name       = var.domain_name
  validation_method = "DNS"
  subject_alternative_names = var.alternative_names
  tags = {
    Name        = "${var.project_prefix}-cert"
    Environment = "Production"
  }
  lifecycle { create_before_destroy = true }
}

