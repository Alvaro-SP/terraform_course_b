locals {
  prefijo = "edutek-${var.entorno}"

  tags_comunes = {
    Proyecto  = "edutek"
    Entorno   = var.entorno
    ManagedBy = "terraform"
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_instance" "web" {
  for_each = var.servidores

  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.tipo_instancia

  tags = {
    Name = "${local.prefijo}-web-${each.key}"
  }
}

resource "aws_s3_bucket" "logs" {
  bucket = "${local.prefijo}-logs"
}
