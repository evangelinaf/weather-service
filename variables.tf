variable "region" {
  description = "AWS region to deploy into. The service just queries wttr.in over HTTPS, so the region is independent of the weather location."
  type        = string
  default     = "us-west-2"
}

variable "aws_profile" {
  description = "Named AWS CLI profile to use. The Terraform workspace must be named \"<aws_profile>-<region>\"."
  type        = string
  default     = "assignment"
}

variable "project_name" {
  description = "Name prefix applied to resources and tags."
  type        = string
  default     = "weather-service"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "AMI id for the EC2 instance"
  type        = string
  default     = "ami-0b76d82b547c3c077"
}

variable "weather_location" {
  description = "Location queried on wttr.in."
  type        = string
  default     = "Helsinki"
}
