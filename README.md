# AWS-IAM-Multi-User-Management-with-Terraform


This Terraform project manages AWS IAM users, groups, and policies following AWS IAM best practices.

## Project Overview

This project creates and manages:
- **4 IAM Groups** with different access levels
- **Multiple IAM Users** assigned to appropriate groups
- **Custom IAM Policies** for specific use cases
- **Strict Password Policy** for account security
- **Access Keys** for programmatic access (where needed)

## Architecture

### IAM Groups and Permissions

| Group | Access Level | Use Case |
|-------|-------------|----------|
| **admins** | Full AWS access | System administrators |
| **developers** | EC2, S3, CloudWatch | Development team |
| **devops** | EC2, ECS, RDS, Lambda, deployment resources | DevOps/SRE team |
| **readonly** | Read-only access to all AWS services | Analysts, managers |

### User Roles

- **Admin Users**: Full administrative access to AWS account
- **Developer Users**: Access to development resources (EC2, S3, logs)
- **DevOps Users**: Infrastructure and deployment management
- **Read-Only Users**: View-only access for monitoring and reporting

## Project Structure

```
.
├── main.tf              # Main Terraform configuration
├── variables.tf         # Variable definitions
├── outputs.tf          # Output definitions
├── terraform.tfvars    # Variable values (customize this)
└── README.md           # This file
```

## Getting Started

### Prerequisites

1. **Terraform** (>= 1.0)
   ```bash
   terraform version
   ```

2. **AWS CLI** configured with appropriate credentials
   ```bash
   aws configure
   ```

3. **AWS Account** with IAM permissions to create users, groups, and policies

### Installation

1. **Clone or create the project directory**
   ```bash
   mkdir terraform-aws-iam
   cd terraform-aws-iam
   ```

2. **Create the Terraform files** (main.tf, variables.tf, outputs.tf, terraform.tfvars)

3. **Customize terraform.tfvars** with your user list
   ```hcl
   admin_users = ["john.admin@company.com"]
   developer_users = ["alice.dev@company.com", "bob.dev@company.com"]
   ```

##  Usage

### Initialize Terraform

```bash
terraform init
```

### Review the execution plan

```bash
terraform plan
```

### Apply the configuration

```bash
terraform apply
```

### View outputs (including sensitive data)

```bash
# View all outputs
terraform output

# View sensitive outputs (passwords, access keys)
terraform output -json devops_access_keys
terraform output -json admin_initial_passwords
```

## Security Best Practices Implemented

1. ✅ **Strong Password Policy**
   - Minimum 14 characters
   - Requires uppercase, lowercase, numbers, and symbols
   - Password expiry after 90 days
   - Prevents password reuse (last 5 passwords)

2. ✅ **Least Privilege Access**
   - Users assigned to appropriate groups based on role
   - Custom policies limit access to specific resources

3. ✅ **Separation of Duties**
   - Different groups for different organizational roles
   - Clear separation between admin, dev, and ops roles

4. ✅ **Secure Credential Management**
   - Initial passwords marked as sensitive in outputs
   - Password reset required on first login
   - Access keys only created when explicitly needed

5. ✅ **Resource Tagging**
   - All users tagged with role and environment
   - Helps with cost tracking and compliance

## Customization

### Adding New Users

Edit `terraform.tfvars`:

```hcl
developer_users = [
  "alice.developer@company.com",
  "bob.developer@company.com",
  "new.user@company.com"  # Add here
]
```

Then run:
```bash
terraform plan
terraform apply
```

### Creating Custom Policies

Add to `main.tf`:

```hcl
resource "aws_iam_policy" "custom_policy" {
  name        = "CustomPolicy"
  description = "Custom policy description"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "service:Action"
        ]
        Resource = "*"
      }
    ]
  })
}
```

### Modifying Access Levels

Edit the policy attachments in `main.tf` to add or remove managed policies:

```hcl
resource "aws_iam_group_policy_attachment" "developers_new_policy" {
  group      = aws_iam_group.developers.name
  policy_arn = "arn:aws:iam::aws:policy/PolicyName"
}
```

## 📊 Managing Access Keys

Access keys should be used sparingly and only for programmatic access. To create access keys:

1. Add the user to `devops_users_with_keys` in `terraform.tfvars`
2. Run `terraform apply`
3. Retrieve the keys: `terraform output -json devops_access_keys`
4. Store keys securely (AWS Secrets Manager, password manager)

**Important**: Never commit access keys to version control!

## Cleanup

To destroy all created resources:

```bash
terraform destroy
```

**Warning**: This will delete all IAM users, groups, and policies created by this project.

## 📚 AWS IAM Best Practices Reference

This project follows AWS IAM best practices:

1. **Grant least privilege** - Start with minimum permissions
2. **Use groups to assign permissions** - Don't attach policies directly to users
3. **Enable MFA** - Consider adding MFA requirements (not included in this basic setup)
4. **Rotate credentials regularly** - Use password policy with expiration
5. **Remove unnecessary credentials** - Delete unused access keys
6. **Use policy conditions** - Add conditions to policies for extra security
7. **Monitor activity** - Use CloudTrail to monitor IAM activities

## Troubleshooting

### Issue: "User already exists"
**Solution**: Import existing users or remove them before running terraform apply
```bash
terraform import aws_iam_user.admin_users[\"user@example.com\"] user@example.com
```

### Issue: Access Denied when creating resources
**Solution**: Ensure your AWS credentials have IAM administrative permissions

### Issue: Password policy conflicts
**Solution**: Remove existing password policy manually or import it:
```bash
terraform import aws_iam_account_password_policy.strict .
```

## Variables Reference

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `aws_region` | AWS region | string | `us-east-1` |
| `environment` | Environment name | string | `dev` |
| `admin_users` | List of admin users | list(string) | `[]` |
| `developer_users` | List of developer users | list(string) | `[]` |
| `devops_users` | List of DevOps users | list(string) | `[]` |
| `readonly_users` | List of read-only users | list(string) | `[]` |
| `devops_users_with_keys` | DevOps users needing access keys | list(string) | `[]` |

## Contributing

To extend this project:
1. Add new groups for additional roles
2. Create custom policies for specific services
3. Implement MFA enforcement
4. Add service accounts for applications
5. Integrate with external identity providers (SAML/OIDC)

##  Important Notes

- **Sensitive Outputs**: Passwords and access keys are marked as sensitive
- **State File**: Contains sensitive data - store securely (use S3 backend with encryption)
- **Production Use**: Add additional security measures (MFA, IP restrictions, etc.)
- **Compliance**: Ensure this setup meets your organization's compliance requirements

