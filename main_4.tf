# ═══════════════════════════════════════════════════════════════
#  CLOUD MIGRATION PROJECT — main.tf
#  This script creates an EC2 instance ready for WordPress
#  running a full LAMP stack (Linux, Apache, MySQL, PHP)
# ═══════════════════════════════════════════════════════════════

# ── PROVIDER ────────────────────────────────────────────────────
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

# ════════════════════════════════════════════════════════════════
#  SECURITY GROUP
#  Port 22  — SSH so you can connect and run commands
#  Port 80  — HTTP so users can visit the WordPress site
#  Port 443 — HTTPS for secure web traffic
# ════════════════════════════════════════════════════════════════

resource "aws_security_group" "wordpress_sg" {
  name        = "wordpress-sg"
  description = "Security group for WordPress LAMP stack"

  # SSH — needed to connect and configure the server
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP — needed for users to visit the WordPress site
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS — secure web traffic
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound so server can download packages
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "wordpress-sg"
  }
}

# ════════════════════════════════════════════════════════════════
#  EC2 INSTANCE
#  t2.micro is fine for WordPress in a learning environment
#  Ubuntu 22.04 LTS — same OS we have been using all along
# ════════════════════════════════════════════════════════════════

resource "aws_instance" "wordpress_ec2" {
  ami                    = "ami-04b4f1a9cf54c11d0"   # Ubuntu 22.04 LTS
  instance_type          = "t2.micro"                 # Free tier eligible
  key_name               = "GameKeys"                 # Your existing key pair
  vpc_security_group_ids = [aws_security_group.wordpress_sg.id]

  # 20GB storage — enough for WordPress, MySQL, and Apache
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "wordpress-server"
  }
}

# ════════════════════════════════════════════════════════════════
#  OUTPUTS
#  Printed after terraform apply finishes
# ════════════════════════════════════════════════════════════════

output "ec2_public_ip" {
  description = "Public IP of WordPress EC2 instance"
  value       = aws_instance.wordpress_ec2.public_ip
}

output "wordpress_url" {
  description = "Visit this URL in your browser to access WordPress"
  value       = "http://${aws_instance.wordpress_ec2.public_ip}"
}

output "ssh_command" {
  description = "Command to SSH into the EC2 instance"
  value       = "ssh -i C:\\GameKeys.pem ubuntu@${aws_instance.wordpress_ec2.public_ip}"
}
