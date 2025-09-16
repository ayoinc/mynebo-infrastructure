output "backend_url" {
  description = "Backend API URL"
  value       = "http://${module.backend.cname}"
}

output "frontend_url" {
  description = "Frontend CloudFront URL"
  value       = "https://${module.frontend.cloudfront_domain_name}"
}

output "database_endpoint" {
  description = "RDS database endpoint"
  value       = module.database.endpoint
  sensitive   = true
}

output "s3_frontend_bucket" {
  description = "S3 bucket for frontend files"
  value       = module.frontend.bucket_id
}

output "s3_deployments_bucket" {
  description = "S3 bucket for deployments"
  value       = module.storage.deployments_bucket_id
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = module.frontend.cloudfront_distribution_id
}

output "ssl_certificate_arn" {
  description = "SSL certificate ARN"
  value       = module.certificates.certificate_arn
}

output "domain_validation_options" {
  description = "Domain validation options for SSL certificate"
  value       = module.certificates.domain_validation_options
}

output "monitoring_dashboard_url" {
  description = "CloudWatch dashboard URL"
  value       = module.monitoring.dashboard_url
}

output "sns_alerts_topic" {
  description = "SNS topic for alerts"
  value       = module.monitoring.sns_topic_arn
}