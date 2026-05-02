locals {
  resolved_ami = var.ami_id != "" ? var.ami_id : data.aws_ami.amazon_linux.id
}

resource "aws_vpc" "main_vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "main_vpc"
  }
}

resource "aws_internet_gateway" "main_igw" {
  vpc_id = aws_vpc.main_vpc.id
}

resource "aws_subnet" "public_sub1" {
  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = var.public_subnet_cidrs[0]
  availability_zone       = var.availability_zones[0]
  map_public_ip_on_launch = true
  tags = {
    Name = "public_sub_1"
  }
}

resource "aws_subnet" "public_sub2" {
  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = var.public_subnet_cidrs[1]
  availability_zone       = var.availability_zones[1]
  map_public_ip_on_launch = true
  tags = {
    Name = "public_sub_2"
  }
}

resource "aws_subnet" "private_sub1" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = var.private_subnet_cidrs[0]
  availability_zone = var.availability_zones[0]
  tags = {
    Name = "private_sub_1"
  }
}

resource "aws_subnet" "private_sub2" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = var.private_subnet_cidrs[1]
  availability_zone = var.availability_zones[1]
  tags = {
    Name = "private_sub_2"
  }
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "main_nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_sub1.id
  depends_on    = [aws_internet_gateway.main_igw]
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main_igw.id
  }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main_nat.id
  }
}

resource "aws_route_table_association" "pub1" {
  subnet_id      = aws_subnet.public_sub1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "pub2" {
  subnet_id      = aws_subnet.public_sub2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "priv1" {
  subnet_id      = aws_subnet.private_sub1.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "priv2" {
  subnet_id      = aws_subnet.private_sub2.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_security_group" "default_sg" {
  name   = "default_sg"
  vpc_id = aws_vpc.main_vpc.id
}

resource "aws_instance" "app1" {
  ami                    = local.resolved_ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_sub1.id
  vpc_security_group_ids = [aws_security_group.default_sg.id]
  tags = {
    Name = "app1"
  }
}

resource "aws_instance" "app2" {
  ami                    = local.resolved_ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_sub2.id
  vpc_security_group_ids = [aws_security_group.default_sg.id]
  tags = {
    Name = "app2"
  }
}

resource "aws_instance" "db1" {
  ami                    = local.resolved_ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private_sub1.id
  vpc_security_group_ids = [aws_security_group.default_sg.id]
  tags = {
    Name = "db1"
  }
}

resource "aws_instance" "db2" {
  ami                    = local.resolved_ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private_sub2.id
  vpc_security_group_ids = [aws_security_group.default_sg.id]
  tags = {
    Name = "db2"
  }
}