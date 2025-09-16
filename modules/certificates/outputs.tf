output "certificate_arn" {
  value = var.domain_name != "" ? aws_acm_certificate.main[0].arn : ""
}

output "domain_validation_options" {
  value = var.domain_name != "" ? aws_acm_certificate.main[0].domain_validation_options : []
}