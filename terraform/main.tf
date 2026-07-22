terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region     = "eu-west-2"
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
}

data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"]
}

resource "aws_key_pair" "zuri_key" {
  key_name   = "zuri-market-key"
  public_key = file("~/.ssh/zuri-market-key.pub")
}

resource "aws_security_group" "zuri_sg" {
  name        = "zuri-market-sg"
  description = "Allow web and ssh traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "zuri_server" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro" # Strictly matches London (eu-west-2) Free Tier eligibility
  key_name      = aws_key_pair.zuri_key.key_name

  vpc_security_group_ids = [aws_security_group.zuri_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              curl -sfL https://k3s.io | sh -
              EOF

  tags = {
    Name = "zuri-market-production-server"
  }
}

output "public_ip" {
  value       = aws_instance.zuri_server.public_ip
  description = "The public IP address of your live production cloud server"
}
