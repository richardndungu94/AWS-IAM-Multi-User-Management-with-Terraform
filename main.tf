# main code for terraform execution

# Terraform block
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Here we created GROUPS - Full access to AWS resources

# Group 1 - Admins
resource "aws_iam_group" "admins" {
  name = "admins"
  path = "/users/"
}

# this block attaches the admin policy to the admin group
resource "aws_iam_group_policy_attachment" "admin_policy" {
  group      = aws_iam_group.admins.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# Developers group - Access to EC2, S3 and basic services access
resource "aws_iam_group" "developers" {
  name = "developers"
  path = "/users/"
}

# THEN we attach the group policy for the developers
# This block is the group policy for the developers

# 1. EC2 access policy
resource "aws_iam_group_policy_attachment" "dev_ec2_policy" {
  group      = aws_iam_group.developers.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}

# 2. S3 Access Policy
resource "aws_iam_group_policy_attachment" "dev_s3_policy" {
  group      = aws_iam_group.developers.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# Policy for developers for CloudWatch Logs read
resource "aws_iam_policy" "cloudwatch_read" {
  name        = "CloudWatchLogsReadAccess"
  description = "Allows read access to cloudwatch logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "dev_cloudwatch_policy" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.cloudwatch_read.arn
}

# Read only Group - views only access
resource "aws_iam_group" "readonly" {
  name = "readonly"
  path = "/users/"
}

resource "aws_iam_group_policy_attachment" "readonly_policy" {
  group      = aws_iam_group.readonly.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# DevOps Group - access EC2, ECS, RDS, Lambda, CloudWatch full access
resource "aws_iam_group" "devops" {
  name = "devops"
  path = "/users/"
}

resource "aws_iam_policy" "devops_policy" {
  name        = "DevOpsAccess"
  description = "Policy for DevOps team with deployment permissions"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:*",
          "ecs:*",
          "ecr:*",
          "rds:*",
          "lambda:*",
          "cloudwatch:*",
          "logs:*",
          "iam:PassRole",
          "elasticloadbalancing:*",
          "autoscaling:*"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::deployment-*",
          "arn:aws:s3:::deployment-*/*"
        ]
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "devops_custom_policy" {
  group      = aws_iam_group.devops.name
  policy_arn = aws_iam_policy.devops_policy.arn
}

# IAM USER

# ADMIN
resource "aws_iam_user" "admin_user" {
  for_each = toset(var.admin_users)

  name = each.value
  path = "/users/"

  tags = {
    Role        = "Admin"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

resource "aws_iam_user_group_membership" "admin_membership" {
  for_each = toset(var.admin_users)
  user     = aws_iam_user.admin_user[each.value].name
  groups   = [
    aws_iam_group.admins.name
  ]
}

# Developers users
resource "aws_iam_user" "dev_users" {
  for_each = toset(var.developer_users)

  name = each.value
  path = "/users/"

  tags = {
    Role        = "Developer"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

resource "aws_iam_user_group_membership" "dev_membership" {
  for_each = toset(var.developer_users)

  user = aws_iam_user.dev_users[each.value].name
  groups = [
    aws_iam_group.developers.name
  ]
}

# DevOps Users
resource "aws_iam_user" "devops_users" {
  for_each = toset(var.devops_users)

  name = each.value
  path = "/users/"

  tags = {
    Role        = "DevOps"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

resource "aws_iam_user_group_membership" "devops_membership" {
  for_each = toset(var.devops_users)

  user = aws_iam_user.devops_users[each.value].name
  groups = [
    aws_iam_group.devops.name
  ]
}

# Read only users
resource "aws_iam_user" "readonly_users" {
  for_each = toset(var.readonly_users)

  name = each.value
  path = "/users/"

  tags = {
    Role        = "ReadOnly"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}

resource "aws_iam_user_group_membership" "readonly_membership" {
  for_each = toset(var.readonly_users)

  user = aws_iam_user.readonly_users[each.value].name
  groups = [
    aws_iam_group.readonly.name
  ]
}

# IAM account Password Policy
resource "aws_iam_account_password_policy" "strict" {
  minimum_password_length         = 14
  require_lowercase_characters    = true
  require_uppercase_characters    = true
  require_numbers                 = true
  require_symbols                 = true
  allow_users_to_change_password  = true
  password_reuse_prevention       = 5
  max_password_age                = 90
}

# ACCESS KEYS (Optional - for programmatic access)
# Create access keys for DevOps users who need programmatic access
resource "aws_iam_access_key" "devops_keys" {
  for_each = toset(var.devops_users_with_keys)

  user = aws_iam_user.devops_users[each.value].name
}

# LOGIN PROFILES (Console Access)
# Enable console access for admin users
resource "aws_iam_user_login_profile" "admin_login" {
  for_each = toset(var.admin_users)

  user                    = aws_iam_user.admin_user[each.value].name
  password_reset_required = true

  lifecycle {
    ignore_changes = [
      password_reset_required
    ]
  }
}

