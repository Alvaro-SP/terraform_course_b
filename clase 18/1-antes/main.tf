terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true
  endpoints {
    ec2 = "http://localhost:4566"
    s3  = "http://localhost:4566"
    sts = "http://localhost:4566"
  }
}

variable "nombres" {
  type    = list(string)
  default = ["alfa", "beta", "gamma"]
}

resource "aws_instance" "web" {
  count = length(var.nombres)

  ami           = "ami-ff0fea8310f3"
  instance_type = "t3.micro"

  tags = {
    Name = "web-prod-${var.nombres[count.index]}"
  }

  lifecycle {
    ignore_changes = all
  }
}

resource "aws_s3_bucket" "logs" {
  bucket = "edutek-logs-prod"

  tags = {
    Name = "edutek-logs-prod"
  }
}
