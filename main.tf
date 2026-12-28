terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Fetch latest Ubuntu 22.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Security Group allowing SSH
resource "aws_security_group" "bootcamp_sg" {
  name        = "bootcamp-hello-world-sg"
  description = "Allow SSH access"

  ingress {
    from_port   = 22
    to_port     = 22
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

# EC2 Instance
resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  key_name               = "AKIA4RRRQTT77LE6XR33!" # Replace with your existing EC2 Key Pair
  vpc_security_group_ids = [aws_security_group.bootcamp_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y git openjdk-17-jdk maven
              cd /home/ubuntu
              git clone https://github.com
              cd FinalProject
              mvn clean package
              java -cp target/hello-world-1.0-SNAPSHOT.jar com.bootcamp.HelloWorld > /home/ubuntu/app_output.log
              EOF

  tags = {
    Name = "DevOps-FinalProject-EC2"
  }
}

output "ec2_public_ip" {
  value = aws_instance.app_server.public_ip
}
