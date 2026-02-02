output "team_domain" {
  description = "your zero trust team domain"
  value       = "${var.team_name}.cloudflareaccess.com"
}

output "included_routes" {
  description = "routes included in the warp tunnel"
  value       = local.include_routes[*].address
}
