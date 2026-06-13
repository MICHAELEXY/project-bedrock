# Subnet group — tells RDS which private subnets it can use
resource "aws_db_subnet_group" "main" {
  name       = "project-bedrock-db-subnets"
  subnet_ids = var.private_subnet_ids

  tags = { Project = var.project_tag }
}

# Security group for RDS — only allows traffic from EKS nodes
resource "aws_security_group" "rds" {
  name        = "project-bedrock-rds-sg"
  description = "Allow DB access from EKS nodes only"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.node_security_group_id]
    description     = "MySQL from EKS nodes"
  }

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.node_security_group_id]
    description     = "PostgreSQL from EKS nodes"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Project = var.project_tag }
}

# Store MySQL password in Secrets Manager
resource "aws_secretsmanager_secret" "mysql_password" {
  name                    = "project-bedrock/mysql-password"
  recovery_window_in_days = 0

  tags = { Project = var.project_tag }
}

resource "aws_secretsmanager_secret_version" "mysql_password" {
  secret_id     = aws_secretsmanager_secret.mysql_password.id
  secret_string = jsonencode({ password = var.db_password_mysql })
}

# Store PostgreSQL password in Secrets Manager
resource "aws_secretsmanager_secret" "postgres_password" {
  name                    = "project-bedrock/postgres-password"
  recovery_window_in_days = 0

  tags = { Project = var.project_tag }
}

resource "aws_secretsmanager_secret_version" "postgres_password" {
  secret_id     = aws_secretsmanager_secret.postgres_password.id
  secret_string = jsonencode({ password = var.db_password_postgres })
}

# MySQL RDS instance
resource "aws_db_instance" "mysql" {
  identifier           = "project-bedrock-mysql"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  db_name              = "retailstore"
  username             = "admin"
  password             = var.db_password_mysql
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  skip_final_snapshot  = true
  multi_az             = false
  publicly_accessible  = false

  tags = { Project = var.project_tag }
}

# PostgreSQL RDS instance
resource "aws_db_instance" "postgres" {
  identifier           = "project-bedrock-postgres"
  engine               = "postgres"
  engine_version       = "15"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  db_name              = "retailstore"
  username             = "dbadmin"
  password             = var.db_password_postgres
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  skip_final_snapshot  = true
  multi_az             = false
  publicly_accessible  = false

  tags = { Project = var.project_tag }
}
