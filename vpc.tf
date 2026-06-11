resource "aws_vpc" "dash_count_app" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true

  tags = {
    name        = "${var.prefix}-vpc-${var.region}"
    environment = "${var.environment}"
  }
}

######### Resources for dashboard #########

resource "aws_subnet" "dashboard" {
  vpc_id                  = aws_vpc.dash_count_app.id
  cidr_block              = var.public_cidr
  map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "dashboard_igw" {
  vpc_id = aws_vpc.dash_count_app.id

  tags = {
    Name = "${var.prefix}-internet-gateway"
  }
}

resource "aws_route_table" "dashboard_rtb" {
  vpc_id = aws_vpc.dash_count_app.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.dashboard_igw.id
  }
}

resource "aws_route_table_association" "dashboard_assoc" {
  subnet_id      = aws_subnet.dashboard.id
  route_table_id = aws_route_table.dashboard_rtb.id
}

resource "aws_nat_gateway" "nat-count" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.dashboard.id

  tags = {
    Name = "nat-gateway-for-counting"
  }
}

resource "aws_security_group" "dashboard_sg" {
  name = "${var.prefix}-security-group"

  vpc_id = aws_vpc.dash_count_app.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    prefix_list_ids = []
  }

  tags = {
    Name = "${var.prefix}-security-group"
  }
}

resource "aws_eip" "dashboard_eip" {
  instance = aws_instance.dashboard.id
  domain   = "vpc"

  tags = {
    Name = "dashboard-eip"
  }
}


######### Resources for counting #########

resource "aws_subnet" "counting" {
  vpc_id     = aws_vpc.dash_count_app.id
  cidr_block = var.private_cidr
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_route_table" "counting_rtb" {
  vpc_id = aws_vpc.dash_count_app.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat-count.id
  }
}

resource "aws_route_table_association" "counting_assoc" {
  subnet_id      = aws_subnet.counting.id
  route_table_id = aws_route_table.counting_rtb.id
}

resource "aws_security_group" "counting_sg" {
  vpc_id = aws_vpc.dash_count_app.id

  ingress {
    description     = "SSH from dashboard"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    cidr_blocks     = ["0.0.0.0/0"]
    security_groups = [aws_security_group.dashboard_sg.id]
  }

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    cidr_blocks     = ["0.0.0.0/0"]
    security_groups = [aws_security_group.dashboard_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
