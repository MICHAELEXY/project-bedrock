variable "project_tag" { type = string }

resource "aws_dynamodb_table" "retail_store" {
  name         = "project-bedrock-retail"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = { Project = var.project_tag }
}

output "table_name" {
  value = aws_dynamodb_table.retail_store.name
}

output "table_arn" {
  value = aws_dynamodb_table.retail_store.arn
}
