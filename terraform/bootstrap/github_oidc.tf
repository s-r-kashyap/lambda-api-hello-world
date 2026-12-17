variable "github_repo" {
  description = "Format: owner/repo"
  type        = string
  default     = "s-r-kashyap/lambda-api-hello-world"
}

# 1. Create the GitHub OIDC Identity Provider
# (Skip this resource if your AWS account already has one for token.actions.githubusercontent.com)
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

# 2. IAM Role that GitHub Actions will assume
resource "aws_iam_role" "github_actions" {
  name = "lambda-api-github-actions-oidc-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          # StringLike is required when using the * wildcard (covers both PRs and main)
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:s-r-kashyap@71712951/lambda-api-hello-world@1500132400:*"
          }
        }
      }
    ]
  })
}

# 3. Attach permissions (use AdministratorAccess only for sandbox/challenge; scope down in prod)
resource "aws_iam_role_policy_attachment" "github_actions_admin" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

output "github_actions_role_arn" {
  value = aws_iam_role.github_actions.arn
}