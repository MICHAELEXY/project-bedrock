variable "region" {
  description = "AWS region to deploy all resources"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "project-bedrock-cluster"
}

variable "vpc_name" {
  description = "Name tag for the VPC"
  type        = string
  default     = "project-bedrock-vpc"
}

variable "student_id" {
  description = "Your student ID used for unique resource names"
  type        = string
  default     = "alt-soe-025-3679"
}

variable "project_tag" {
  description = "Mandatory project tag applied to all resources"
  type        = string
  default     = "karatu-2025-capstone"
}

variable "db_password_mysql" {
  description = "Password for the MySQL RDS instance"
  type        = string
  sensitive   = true
}

variable "db_password_postgres" {
  description = "Password for the PostgreSQL RDS instance"
  type        = string
  sensitive   = true
}
