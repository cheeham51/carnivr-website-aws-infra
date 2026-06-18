# ── Blog images S3 bucket (served via CloudFront/OAC, bucket stays private) ─────

resource "aws_s3_bucket" "blog_images" {
  bucket = "${var.project_name}-blog-images"
}

resource "aws_s3_bucket_versioning" "blog_images" {
  bucket = aws_s3_bucket.blog_images.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "blog_images" {
  bucket                  = aws_s3_bucket.blog_images.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "blog_images" {
  bucket = aws_s3_bucket.blog_images.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Allow only CloudFront (via OAC) to read objects; deny all non-HTTPS requests.
resource "aws_s3_bucket_policy" "blog_images" {
  bucket = aws_s3_bucket.blog_images.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontOAC"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.blog_images.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.blog_images.arn
          }
        }
      },
      {
        Sid       = "DenyNonHTTPS"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.blog_images.arn,
          "${aws_s3_bucket.blog_images.arn}/*",
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      },
    ]
  })
}

# ── CloudFront for blog images ──────────────────────────────────────────────────

resource "aws_cloudfront_origin_access_control" "blog_images" {
  name                              = "${var.project_name}-blog-images-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "blog_images" {
  enabled     = true
  price_class = "PriceClass_All"

  origin {
    domain_name              = aws_s3_bucket.blog_images.bucket_regional_domain_name
    origin_id                = "s3-blog-images"
    origin_access_control_id = aws_cloudfront_origin_access_control.blog_images.id
  }

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "s3-blog-images"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

# ── Blog articles S3 bucket (private — markdown source for the build) ────────────

resource "aws_s3_bucket" "blog_articles" {
  bucket = "${var.project_name}-blog-articles"
}

resource "aws_s3_bucket_versioning" "blog_articles" {
  bucket = aws_s3_bucket.blog_articles.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "blog_articles" {
  bucket                  = aws_s3_bucket.blog_articles.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "blog_articles" {
  bucket = aws_s3_bucket.blog_articles.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Deny all non-HTTPS requests to the articles bucket.
resource "aws_s3_bucket_policy" "blog_articles" {
  bucket = aws_s3_bucket.blog_articles.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyNonHTTPS"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.blog_articles.arn,
          "${aws_s3_bucket.blog_articles.arn}/*",
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      },
    ]
  })
}

# ── Blog AI agent IAM user (write-only to the two blog buckets) ──────────────────

resource "aws_iam_user" "blog_agent" {
  name = "${var.project_name}-blog-agent"
}

resource "aws_iam_user_policy" "blog_agent" {
  name = "${var.project_name}-blog-agent"
  user = aws_iam_user.blog_agent.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "WriteArticles"
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${aws_s3_bucket.blog_articles.arn}/*"
      },
      {
        Sid      = "UploadImages"
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${aws_s3_bucket.blog_images.arn}/*"
      },
    ]
  })
}
