variable "project_name" {
  description = "Project name"
  type        = string
}

variable "domain_name" {
  description = "Domain name for SSL certificate (leave empty to skip SSL)"
  type        = string
  default     = ""
}