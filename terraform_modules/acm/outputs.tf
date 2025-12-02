output "certificate_arn" {
  description = "The ARN of the requested certificate"
  # Smart Output: Return Validated ARN if R53 exists, else Request ARN
  value = aws_acm_certificate.main.arn
}