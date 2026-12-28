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

# Automatically fetch the latest Ubuntu 22.04 LTS AMI in us-east-1
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Security Group allowing SSH (Port 22)
resource "aws_security_group" "bootcamp_sg" {
  name        = "bootcamp-finalproject-sg"
  description = "Allow SSH access for DevOps FinalProject"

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

# EC2 Instance that installs Java/Maven, clones FinalProject, builds, and runs it
resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  key_name               = "MyfirstKeyPair" 
  vpc_security_group_ids = [aws_security_group.bootcamp_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y git openjdk-17-jdk maven
              git clone https://github.com/lexkidz-cayu/FinalProject /home/ubuntu/FinalProject
              cd /home/ubuntu/FinalProject
              export MAVEN_OPTS="-Xmx512m -Dmaven.wagon.http.connectionTimeout=15000 -Dmaven.wagon.http.readTimeout=15000"
              mvn clean package
              java -cp target/hello-world-1.0-SNAPSHOT.jar com.bootcamp.HelloWorld > /home/ubuntu/app_output.log 2>&1
              chown -R ubuntu:ubuntu /home/ubuntu/FinalProject /home/ubuntu/app_output.log
              EOF

  tags = {
    Name = "DevOps-FinalProject-EC2"
  }
}


# Outputs printed in Jenkins console after apply
output "ec2_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "ssh_command" {
  description = "Command to connect to the EC2 instance"
  value       = "ssh -i ~/.ssh/YOUR_KEY.pem ubuntu@${aws_instance.app_server.public_ip}"
}
