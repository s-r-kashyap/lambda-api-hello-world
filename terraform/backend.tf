terraform {
  backend "s3" {
    bucket         = "lambda-api-hello-world-tfstate"
    key            = "lambda-api/terraform.tfstate"
    region         = "ap-south-1"
    use_lockfile   = true
    encrypt        = true
  }
}