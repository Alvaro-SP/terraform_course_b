resource "aws_vpc" "tienda" {
  cidr_block = "10.17.0.0/16"
}

resource "aws_subnet" "publica" {
  vpc_id     = aws_vpc.tienda.id
  cidr_block = "10.17.1.0/24"
}

resource "aws_security_group" "web" {
  name        = "tienda-web"
  description = "Trafico hacia el servidor web"
  vpc_id      = aws_vpc.tienda.id
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.web.id
  description       = "HTTPS publico"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web.id
  description       = "SSH de administracion"

  cidr_ipv4   = "203.0.113.10/32"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}
