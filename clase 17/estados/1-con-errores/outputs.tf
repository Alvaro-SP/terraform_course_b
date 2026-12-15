output "servidor_web" {
  description = "ID y tipo del servidor web."
  value       = "${aws_instance.web.id} (${aws_instance.web.instance_type})"
}

output "bucket_facturas" {
  value = aws_s3_bucket.facturas.bucket
}
