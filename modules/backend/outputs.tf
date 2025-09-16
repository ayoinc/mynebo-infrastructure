output "cname" {
  value = aws_elastic_beanstalk_environment.backend.cname
}

output "endpoint_url" {
  value = aws_elastic_beanstalk_environment.backend.endpoint_url
}