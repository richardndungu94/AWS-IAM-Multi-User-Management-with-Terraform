

# variables 

variable "aws_region" {
  description ="Aws region for resource "
  type = string
  default = "us-east-1"
  }
  
variable "environment' {
  description ="Environment name (dev,staging,production)"
  type = string
  default="dev"
 }

variable "admin_users" {
  description = "List of admin users to create"
  type = list(string)
  default =[]
  
  }
  
variable "developer_users" {
  description = "List of developer users to create'
  type = list(string)
  default=[]
  }
  
variable "devops_user" {
 description = "List of DevOps users to create"
 type =list(string)
 default= []
 }

variable "readonly_users" {
  description = "List of read-only users to create"
  type = list(string)
  default = []
  
 }
 
variable "devops_users_with_keys" {
   description = "List pf Devops users who need access keys for programmatic access
   type = list (string)
   default = []
}
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
  
