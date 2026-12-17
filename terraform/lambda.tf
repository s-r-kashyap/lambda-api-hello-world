resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${var.project_name}-${terraform.workspace}"
  retention_in_days = 14
}

resource "aws_lambda_function" "app" {
  function_name = "${var.project_name}-${terraform.workspace}"
  role          = aws_iam_role.lambda_exec.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.app.repository_url}:${var.image_tag}"
  memory_size   = 256
  timeout       = 15

  tracing_config {
    mode = "Active" # Enables AWS X-Ray distributed tracing
  }

  vpc_config {
    subnet_ids         = aws_subnet.private[*].id
    security_group_ids = [aws_security_group.lambda_sg.id]
  }

  depends_on = [aws_cloudwatch_log_group.lambda_logs]
}