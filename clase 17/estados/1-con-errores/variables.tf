variable "aws_region" {
  description = "Región donde se crea la infraestructura."
  type        = string
  default     = "sa-east-1"
}

variable "ami_id" {
  description = "AMI de las instancias (una de las que trae LocalStack)."
  type        = string
  default     = "ami-ff0fea8310f3"
}

variable "cantidad_workers" {
  description = "Servidores temporales para la prueba de carga (Lab 5)."
  type        = number
  default     = 0
}
