# Ubuntu 22.04
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Security group
resource "aws_security_group" "this" {
  name        = "${var.env}-${var.app_name}-sg"
  description = "Security group for ${var.app_name}"
  vpc_id      = var.vpc_id

  # 1. Lista de reguli
  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = "tcp"
      cidr_blocks = ingress.value.cidrs
    }
  }

  # 2. Regula speciala pentru SSH din Bastion
  dynamic "ingress" {
    for_each = var.allow_ssh_from_sg_id != null ? [1] : []

    content {
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [var.allow_ssh_from_sg_id] # SG to SG
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Instanta EC2
resource "aws_instance" "this" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id

  vpc_security_group_ids = [aws_security_group.this.id]

  user_data = var.user_data_script

  tags = {
    Name = "${var.env}-${var.app_name}"
  }
}