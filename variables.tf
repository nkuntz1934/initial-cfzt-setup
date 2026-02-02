variable "cloudflare_account_id" {
  type = string
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "team_name" {
  description = "becomes <team_name>.cloudflareaccess.com"
  type        = string
}

variable "organization_name" {
  type    = string
  default = null
}

variable "private_subnet" {
  description = "your private network cidr to include in warp tunnel"
  type        = string
}

variable "additional_include_subnets" {
  type    = list(string)
  default = []
}

variable "allowed_email_domains" {
  description = "list of email domains allowed for warp device enrollment (e.g. ['example.com', 'corp.io'])"
  type        = list(string)
}
