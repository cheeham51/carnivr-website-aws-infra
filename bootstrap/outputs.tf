output "terraform_state_bucket" {
  description = "Name of the S3 bucket used for Terraform state — set this as the TF_STATE_BUCKET GitHub Actions variable"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "github_actions_role_arn" {
  description = "ARN of the IAM role for GitHub Actions — set this as the AWS_ROLE_ARN GitHub Actions secret"
  value       = aws_iam_role.github_actions.arn
}
