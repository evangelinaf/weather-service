# Remote state backend (S3).

terraform {
  backend "s3" {
    bucket       = "cloud-assignment-terraform-state"
    key          = "weather-service/terraform.tfstate"
    region       = "us-west-2" # region of the bucket
    profile      = "assignment"
    encrypt      = true
    use_lockfile = true
  }
}