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

resource "aws_instance" "web" {
  ami       = "ami-0b0ea68c435eb488d"
  subnet_id = "subnet-04caff7c6862438f2"

  vpc_security_group_ids = ["sg-030d4374ba3ba84cb"]
  instance_type          = "t2.micro"
  key_name               = "vockey"

  tags = {
    Name = "demo-terraform"
  }
}
