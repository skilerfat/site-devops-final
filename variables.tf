variable "account_id" {
  type        = string
  description = "ID da conta Cloudflare"
}

variable "nome_projeto" {
  type        = string
  description = "Nome do projeto no Cloudflare Pages"
  default     = "horta-viva-leo-2026"
}
