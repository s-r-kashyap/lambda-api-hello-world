variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "project_name" {
  type    = string
  default = "lambda-api-hello-world"
}

variable "image_tag" {
  type    = string
  default = "latest"
}