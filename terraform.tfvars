# AWS Region Configuration
aws_region  = "us-east-1"
environment = "dev"

# Admin Users - Full AWS access
admin_users = [
  "john-admin",
  "jane-admin"
]

# Developer Users - EC2, S3, CloudWatch access
developer_users = [
  "alice-dev",
  "bob-dev",
  "charlie-dev"
]

# DevOps Users - Deployment and infrastructure management
devops_users = [
  "david-devops",
  "emma-devops"
]

# DevOps users who need programmatic access (access keys)
devops_users_with_keys = [
  "david-devops"
]

# Read-Only Users - View-only access to AWS resources
readonly_users = [
  "frank-analyst",
  "grace-manager"
]
