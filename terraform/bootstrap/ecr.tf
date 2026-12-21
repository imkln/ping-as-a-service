resource "aws_ecr_repository" "ping" {
  name                 = var.app_name
  image_tag_mutability = "IMMUTABLE"
}

resource "aws_ecr_repository" "preview" {
  name                 = "${var.app_name}-preview"
  image_tag_mutability = "IMMUTABLE"
}

locals {
  publisher_repositories = {
    "repo:${var.github_repository}:ref:refs/heads/${var.github_branch}" = aws_ecr_repository.ping.arn
    "repo:${var.github_repository}:pull_request"                        = aws_ecr_repository.preview.arn
  }
}

resource "aws_iam_role" "publisher" {
  name = "${var.app_name}-image-publisher"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = data.aws_iam_openid_connect_provider.github.arn }
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = keys(local.publisher_repositories)
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "publish" {
  name = "publish-image"
  role = aws_iam_role.publisher.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [{
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      }],
      [for subject, repository in local.publisher_repositories : {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage"
        ]
        Resource = repository
        Condition = {
          StringEquals = { "token.actions.githubusercontent.com:sub" = subject }
        }
      }]
    )
  })
}
