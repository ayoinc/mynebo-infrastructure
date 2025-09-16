variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs"
  type        = list(string)
}

variable "deployment_bucket" {
  description = "S3 bucket for deployments"
  type        = string
}

variable "source_code_path" {
  description = "Path to source code zip"
  type        = string
}

variable "version_label" {
  description = "Application version label"
  type        = string
  default     = "v1.0.0"
}

variable "solution_stack_name" {
  description = "Elastic Beanstalk solution stack"
  type        = string
  default     = "64bit Amazon Linux 2023 v6.6.4 running Node.js 20"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "environment_variables" {
  description = "Environment variables"
  type        = map(string)
  default     = {}
}

variable "web_security_group_id" {
  description = "Web security group ID"
  type        = string
}

variable "environment_type" {
  description = "Environment type (SingleInstance or LoadBalanced)"
  type        = string
  default     = "SingleInstance"
}

variable "ssl_certificate_arn" {
  description = "SSL certificate ARN for HTTPS"
  type        = string
  default     = ""
}