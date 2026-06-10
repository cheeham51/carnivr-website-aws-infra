output "cloudfront_domain" {
  description = "CloudFront distribution domain — use this as your app URL"
  value       = aws_cloudfront_distribution.website.domain_name
}

output "website_bucket" {
  description = "S3 bucket name — upload build artifacts here to deploy"
  value       = aws_s3_bucket.website.bucket
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID — needed to create cache invalidations on deploy"
  value       = aws_cloudfront_distribution.website.id
}

output "frontend_deploy_role_arn" {
  description = "IAM role ARN for the frontend repo GitHub Actions — set as AWS_ROLE_ARN secret in the frontend repo"
  value       = aws_iam_role.frontend_deploy.arn
}
