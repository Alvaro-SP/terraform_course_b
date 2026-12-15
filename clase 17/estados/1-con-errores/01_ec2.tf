resource "aws_instance" "web" {
  ami = var.ami_id

  instance_type = "m5.24xlarge"

  subnet_id              = aws_subnet.publica.id
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = { Name = "tienda-web" }
}

resource "aws_instance" "worker" {
  count = var.cantidad_workers

  ami                    = var.ami_id
  instance_type          = "t3.large"
  subnet_id              = aws_subnet.publica.id
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = { Name = "tienda-worker-${count.index + 1}" }
}
