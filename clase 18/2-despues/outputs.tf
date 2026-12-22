output "servidores" {
  description = "ID de cada servidor web, por nombre."
  value       = { for nombre, srv in aws_instance.web : nombre => srv.id }
}

output "ami_usada" {
  description = "AMI que encontró el data source."
  value       = data.aws_ami.amazon_linux.id
}

output "bucket_logs" {
  description = "Nombre del bucket de logs."
  value       = aws_s3_bucket.logs.bucket
}
