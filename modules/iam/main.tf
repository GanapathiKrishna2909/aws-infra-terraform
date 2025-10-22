################################################################################
# IAM Module — CI/CD role, cross-account access, admin groups
################################################################################

# ─── CI/CD Deploy Role ────────────────────────────────────────────────────────
resource "aws_iam_role" "cicd" {
  name        = "${var.name_prefix}-cicd-role"
  description = "Role for CI/CD pipelines to deploy to ECS and update infrastructure"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ecs.amazonaws.com" }
        Action    = "sts:AssumeRole"
      },
      {
        Effect = "Allow"
        Principal = {
          AWS = var.cicd_trusted_arns
        }
        Action    = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.cicd_external_id
          }
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_policy" "cicd" {
  name        = "${var.name_prefix}-cicd-policy"
  description = "Permissions for CI/CD to deploy ECS services and update secrets"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ECRAccess"
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
        ]
        Resource = "*"
      },
      {
        Sid    = "ECSDeployment"
        Effect = "Allow"
        Action = [
          "ecs:DescribeServices",
          "ecs:UpdateService",
          "ecs:DescribeTaskDefinition",
          "ecs:RegisterTaskDefinition",
          "ecs:ListTasks",
          "ecs:DescribeTasks",
        ]
        Resource = "*"
      },
      {
        Sid    = "IAMPassRole"
        Effect = "Allow"
        Action = ["iam:PassRole"]
        Resource = [
          "arn:aws:iam::*:role/${var.name_prefix}-ecs-*",
        ]
      },
      {
        Sid    = "SecretsAccess"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:UpdateSecret",
        ]
        Resource = "arn:aws:secretsmanager:*:*:secret:${var.name_prefix}/*"
      },
      {
        Sid    = "CloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
        ]
        Resource = "*"
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "cicd" {
  role       = aws_iam_role.cicd.name
  policy_arn = aws_iam_policy.cicd.arn
}

# ─── Developer Read-Only Role ─────────────────────────────────────────────────
resource "aws_iam_role" "developer" {
  name        = "${var.name_prefix}-developer-role"
  description = "Read-only access for developers"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = var.developer_trusted_arns }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "developer_readonly" {
  role       = aws_iam_role.developer.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_policy" "developer_exec" {
  name        = "${var.name_prefix}-developer-exec"
  description = "Allow developers to exec into ECS containers"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "ecs:ExecuteCommand",
        "ssm:StartSession",
        "logs:GetLogEvents",
        "logs:FilterLogEvents",
      ]
      Resource = "*"
      Condition = {
        StringEquals = {
          "aws:RequestedRegion" = var.aws_region
        }
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "developer_exec" {
  role       = aws_iam_role.developer.name
  policy_arn = aws_iam_policy.developer_exec.arn
}

// Updated: 2024-07-22

// Updated: 2024-07-26

// Updated: 2024-08-30

// Updated: 2024-12-24

// Updated: 2025-03-05

// Updated: 2025-05-31

// Updated: 2025-07-03

// Updated: 2025-10-22
