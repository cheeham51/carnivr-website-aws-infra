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

variable "github_org" {
  description = "GitHub organization or username that owns the infra repo"
  type        = string
  default     = "cheeham51"
}

variable "github_repo" {
  description = "GitHub repository name for the infra repo"
  type        = string
  default     = "carnivr-website-aws-infra"
}

variable "create_oidc_provider" {
  description = "Set to false if the GitHub OIDC provider already exists in your AWS account"
  type        = bool
  default     = false
}
