data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-*-x86_64"]
  }
}

resource "aws_vpc" "lab" {
  cidr_block = "10.28.0.0/16"
  tags       = { Name = "lab-28-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.lab.id
  cidr_block = "10.28.1.0/24"
  tags       = { Name = "lab-28-subnet" }
}

resource "aws_internet_gateway" "lab" {
  vpc_id = aws_vpc.lab.id
  tags   = { Name = "lab-28-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }

  tags = { Name = "lab-28-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Terraform removes the default "allow all outbound" rule, and none is added back:
# the server never starts a connection, and replies are allowed automatically.
resource "aws_security_group" "web" {
  name        = "lab-28-web-sg"
  description = "Lab 28 web: HTTP from one address only"
  vpc_id      = aws_vpc.lab.id
  tags        = { Name = "lab-28-web-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = var.allowed_cidr
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_instance" "web" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true
  user_data                   = file("${path.module}/../src/user-data.sh")

  metadata_options {
    http_tokens = "required"
  }

  # A newer image being published shouldn't replace a running server.
  lifecycle {
    ignore_changes = [ami]
  }

  tags = { Name = "lab-28-web" }

  depends_on = [aws_route_table_association.public]
}
