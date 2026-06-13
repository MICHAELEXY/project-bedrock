variable "project_tag" { type = string }
variable "assets_bucket_arn" { type = string }

# Create the developer IAM user
resource "aws_iam_user" "dev_view" {
  name = "bedrock-dev-view"
  tags = { Project = var.project_tag }
}

# Allow console login with a password
resource "aws_iam_user_login_profile" "dev_view" {
  user                    = aws_iam_user.dev_view.name
  password_reset_required = false
}

# Attach AWS read-only policy — can view everything but change nothing
resource "aws_iam_user_policy_attachment" "readonly" {
  user       = aws_iam_user.dev_view.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Custom policy: allow uploading to the assets S3 bucket only
resource "aws_iam_policy" "s3_put" {
  name        = "bedrock-dev-s3-put"
  description = "Allows bedrock-dev-view to upload files to the assets bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = "${var.assets_bucket_arn}/*"
    }]
  })

  tags = { Project = var.project_tag }
}

resource "aws_iam_user_policy_attachment" "s3_put" {
  user       = aws_iam_user.dev_view.name
  policy_arn = aws_iam_policy.s3_put.arn
}

# Programmatic access keys for the grader to use
resource "aws_iam_access_key" "dev_view" {
  user = aws_iam_user.dev_view.name
}

output "dev_view_access_key_id" {
  value = aws_iam_access_key.dev_view.id
}

output "dev_view_secret_access_key" {
  value     = aws_iam_access_key.dev_view.secret
  sensitive = true
}

output "dev_view_password" {
  value     = aws_iam_user_login_profile.dev_view.password
  sensitive = true
}
