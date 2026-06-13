output "mysql_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

output "postgres_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

output "mysql_secret_arn" {
  value = aws_secretsmanager_secret.mysql_password.arn
}

output "postgres_secret_arn" {
  value = aws_secretsmanager_secret.postgres_password.arn
}

output "mysql_username" {
  value = aws_db_instance.mysql.username
}

output "postgres_username" {
  value = aws_db_instance.postgres.username
}