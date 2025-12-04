provider "aws" {
  region = "ap-south-2"
}

# -------------------------
# VPC
# -------------------------
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = { Name = "Yash_Jauhri_VPC" }
}

# Subnet creation helper
locals {
  subnets = {
    public_a  = { cidr = "10.0.1.0/24", az = "ap-south-2a", public = true }
    public_b  = { cidr = "10.0.2.0/24", az = "ap-south-2b", public = true }
    private_a = { cidr = "10.0.3.0/24", az = "ap-south-2a", public = false }
    private_b = { cidr = "10.0.4.0/24", az = "ap-south-2b", public = false }
  }
}

# -------------------------
# Dynamic subnet creation
# -------------------------
resource "aws_subnet" "subnets" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.public

  tags = { Name = "Yash_Jauhri_${title(replace(each.key, "_", "_"))}" }
}

# -------------------------
# INTERNET GATEWAY
# -------------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "Yash_Jauhri_IGW" }
}

# -------------------------
# NAT + Elastic IP
# -------------------------
resource "aws_eip" "nat_eip" {
  domain = "vpc"
  tags   = { Name = "Yash_Jauhri_NAT_EIP" }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.subnets["public_a"].id

  tags = { Name = "Yash_Jauhri_NAT_GW" }
}

# -------------------------
# ROUTE TABLES
# -------------------------
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "Yash_Jauhri_Public_RT" }
}

resource "aws_route_table_association" "public_associations" {
  for_each = {
    a = aws_subnet.subnets["public_a"].id
    b = aws_subnet.subnets["public_b"].id
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = { Name = "Yash_Jauhri_Private_RT" }
}

resource "aws_route_table_association" "private_associations" {
  for_each = {
    a = aws_subnet.subnets["private_a"].id
    b = aws_subnet.subnets["private_b"].id
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.private_rt.id
}
