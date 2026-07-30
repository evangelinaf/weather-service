output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = aws_lb.this.dns_name
}

output "service_url" {
  description = "Open this in a browser, or curl it."
  value       = "http://${aws_lb.this.dns_name}"
}

output "test_command" {
  description = "Command to verify the service returns Helsinki weather."
  value       = "curl http://${aws_lb.this.dns_name}"
}

output "instance_id" {
  description = "EC2 instance id."
  value       = aws_instance.web.id
}

output "ssm_start_session" {
  description = "Connect to the instance without SSH, via SSM Session Manager."
  value       = "aws ssm start-session --target ${aws_instance.web.id} --region ${var.region} --profile ${var.aws_profile}"
}
