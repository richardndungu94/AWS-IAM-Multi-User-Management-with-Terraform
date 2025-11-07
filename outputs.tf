


output "admin_users" {
  description = "Admin user details"
  value = {
    for user in aws_iam_user.admin_users : user.name => {
      arn  = user.arn
      name = user.name
      path = user.path
    }
  }
}

output "developer_users" {
  description = "Developer user details"
  value = {
    for user in aws_iam_user.dev_users : user.name => {
      arn  = user.arn
      name = user.name
      path = user.path
    }
  }
}

output "devops_users" {
  description = "DevOps user details"
  value = {
    for user in aws_iam_user.devops_users : user.name => {
      arn  = user.arn
      name = user.name
      path = user.path
    }
  }
}

output "readonly_users" {
  description = "Read-only user details"
  value = {
    for user in aws_iam_user.readonly_users : user.name => {
      arn  = user.arn
      name = user.name
      path = user.path
    }
  }
}

output "iam_groups" {
  description = "IAM groups created"
  value = {
    admins = {
      name = aws_iam_group.admins.name
      arn  = aws_iam_group.admins.arn
    }
    developers = {
      name = aws_iam_group.developers.name
      arn  = aws_iam_group.developers.arn
    }
    devops = {
      name = aws_iam_group.devops.name
      arn  = aws_iam_group.devops.arn
    }
    readonly = {
      name = aws_iam_group.readonly.name
      arn  = aws_iam_group.readonly.arn
    }
  }
}

output "devops_access_keys" {
  description = "Access keys for DevOps users (sensitive - store securely)"
  sensitive   = true
  value = {
    for key, user in aws_iam_access_key.devops_keys : key => {
      access_key_id     = user.id
      secret_access_key = user.secret
    }
  }
}

output "admin_initial_passwords" {
  description = "Initial passwords for admin users (sensitive - share securely)"
  sensitive   = true
  value = {
    for key, profile in aws_iam_user_login_profile.admin_login : key => profile.password
  }
}






















  
  
  
