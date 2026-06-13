# Fetch the list of available AZs in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# The VPC itself — the private network that contains everything
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = var.vpc_name
    Project = var.project_tag
  }
}

# Public subnets — accessible from the internet (ALB lives here)
resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name                     = "${var.vpc_name}-public-${count.index + 1}"
    Project                  = var.project_tag
    "kubernetes.io/role/elb" = "1"
  }
}

# Private subnets — not reachable from internet (EKS nodes, RDS live here)
resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 10}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name                              = "${var.vpc_name}-private-${count.index + 1}"
    Project                           = var.project_tag
    "kubernetes.io/role/internal-elb" = "1"
  }
}

# Internet Gateway — the door between the VPC and the public internet
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "${var.vpc_name}-igw"
    Project = var.project_tag
  }
}

# Elastic IP for the NAT Gateway (a fixed public IP address)
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name    = "${var.vpc_name}-nat-eip"
    Project = var.project_tag
  }
}

# NAT Gateway — allows private subnet resources to reach the internet
# (for downloading updates) without being reachable from the internet
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name    = "${var.vpc_name}-nat"
    Project = var.project_tag
  }
}

# Route table for public subnets — sends all traffic to Internet Gateway
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name    = "${var.vpc_name}-public-rt"
    Project = var.project_tag
  }
}

# Route table for private subnets — sends internet traffic through NAT
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name    = "${var.vpc_name}-private-rt"
    Project = var.project_tag
  }
}

# Associate public route table with public subnets
resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Associate private route table with private subnets
resource "aws_route_table_association" "private" {
  count          = 2
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
