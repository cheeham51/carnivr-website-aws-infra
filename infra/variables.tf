variable "project_name" {
  description = "Project name used as a prefix for all resource names"
  type        = string
  default     = "carnivr"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-2"
}

variable "github_frontend_org" {
  description = "GitHub organization or username that owns the frontend repo"
  type        = string
  default     = "cheeham51"
}

variable "github_frontend_repo" {
  description = "GitHub repository name for the frontend app"
  type        = string
  default     = "carnivr-website-aws-infra"
}

variable "github_frontend_branch" {
  description = "Branch in the frontend repo that is allowed to deploy"
  type        = string
  default     = "main"
}
