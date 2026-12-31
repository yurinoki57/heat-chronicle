variable "github_owner" {
  description = "Current login of the Heat Chronicle repository owner"
  type        = string
  default     = "yurinoki57"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]*$", var.github_owner))
    error_message = "Specify a single GitHub login without a repository path."
  }
}

variable "github_repository" {
  description = "GitHub repository name"
  type        = string
  default     = "heat-chronicle"
}

# --- AWS デプロイ関連 ---

variable "aws_role_arn" {
  description = "IAM role ARN for GitHub Actions OIDC deploy"
  type        = string
  sensitive   = true
}

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "ap-northeast-1"
}

variable "cloudfront_distribution_id" {
  description = "CloudFront distribution ID for cache invalidation"
  type        = string
}

variable "ecr_repository_url" {
  description = "ECR repository URL for backend Docker images"
  type        = string
}

variable "lambda_function_name" {
  description = "Lambda function name for backend"
  type        = string
}

variable "vite_api_url" {
  description = "Public API origin for Vite frontend builds"
  type        = string
}

variable "s3_bucket_name" {
  description = "S3 bucket name for frontend deployment"
  type        = string
}
