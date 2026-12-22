variable "region" {
  description = "Región de AWS donde se crea todo."
  type        = string
  default     = "us-east-1"
}

variable "entorno" {
  description = "Entorno: dev, staging o prod."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.entorno)
    error_message = "Usa dev, staging o prod."
  }
}

variable "tipo_instancia" {
  description = "Tamaño de los servidores web."
  type        = string
  default     = "t3.micro"
}

variable "servidores" {
  description = "Nombres de los servidores web (uno por elemento)."
  type        = set(string)
  default     = ["alfa", "beta", "gamma"]
}
