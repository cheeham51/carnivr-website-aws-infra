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

output "blog_images_bucket" {
  description = "S3 bucket name for blog images (private; served via CloudFront)"
  value       = aws_s3_bucket.blog_images.bucket
}

output "blog_images_cloudfront_domain" {
  description = "CloudFront domain for serving blog images"
  value       = aws_cloudfront_distribution.blog_images.domain_name
}

output "blog_articles_bucket" {
  description = "S3 bucket name for blog markdown articles (private)"
  value       = aws_s3_bucket.blog_articles.bucket
}

output "blog_agent_user_name" {
  description = "IAM user name for the blog AI agent (create access keys for it separately)"
  value       = aws_iam_user.blog_agent.name
}
