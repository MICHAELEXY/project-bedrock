variable "project_tag" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "node_security_group_id" { type = string }
variable "db_password_mysql" {
  type      = string
  sensitive = true
}
variable "db_password_postgres" {
  type      = string
  sensitive = true
}
