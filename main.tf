terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

variable "db_password" {
  type      = string
  sensitive = true
}

# Latest Amazon Linux image
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# EC2 instance
resource "aws_instance" "web" {
  ami           = data.aws_ami.al2023.id
  instance_type = "t3.micro"
  tags = {
    Name = "assignment3-ec2"
  }
}

# MySQL RDS instance
resource "aws_db_instance" "mysql" {
  identifier          = "assignment3-mysql"
  engine              = "mysql"
  engine_version      = "8.4"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  db_name             = "assignmentdb"
  username            = "admin"
  password            = var.db_password
  publicly_accessible = false
  skip_final_snapshot = true
}

# S3 bucket (name must be unique)
resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "files" {
  bucket = "assignment3-bucket-${random_id.suffix.hex}"
}

output "ec2_instance_id" {
  value = aws_instance.web.id
}

output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

output "s3_bucket_name" {
  value = aws_s3_bucket.files.bucket
}

