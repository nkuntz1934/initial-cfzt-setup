# zero trust organization
resource "cloudflare_zero_trust_organization" "org" {
  account_id  = var.cloudflare_account_id
  name        = coalesce(var.organization_name, var.team_name)
  auth_domain = "${var.team_name}.cloudflareaccess.com"
}

# global device settings - enable tcp/udp/icmp proxy
resource "cloudflare_zero_trust_gateway_settings" "settings" {
  account_id = var.cloudflare_account_id

  settings = {
    protocol_detection = {
      enabled = true
    }
  }
}

# cgnat ranges used by cloudflare for private network routing
locals {
  # cloudflare cgnat ranges for private network access
  cloudflare_cgnat_ipv4 = "100.96.0.0/12"
  cloudflare_cgnat_ipv6 = "fd00::/8"

  # initial resolved ip ranges for public hostname routing
  initial_resolved_ipv4 = "100.80.0.0/16"
  initial_resolved_ipv6 = "2606:4700:0cf1:4000::/64"

  # combine all include routes
  include_routes = concat(
    [
      { address = var.private_subnet, description = "private network" },
      { address = local.cloudflare_cgnat_ipv4, description = "cloudflare cgnat ipv4" },
      { address = local.cloudflare_cgnat_ipv6, description = "cloudflare cgnat ipv6" },
      { address = local.initial_resolved_ipv4, description = "initial resolved ip ipv4" },
      { address = local.initial_resolved_ipv6, description = "initial resolved ip ipv6" },
    ],
    [for subnet in var.additional_include_subnets : { address = subnet, description = "additional subnet" }]
  )
}

# default device profile with masque and include mode
resource "cloudflare_zero_trust_device_default_profile" "default" {
  account_id = var.cloudflare_account_id

  tunnel_protocol = "masque"

  service_mode_v2 = {
    mode = "warp"
  }

  include = local.include_routes
}

# separate resource for device settings (proxy toggles)
resource "cloudflare_zero_trust_device_settings" "proxy" {
  account_id                = var.cloudflare_account_id
  gateway_proxy_enabled     = true
  gateway_udp_proxy_enabled = true
}

# icmp proxy - not yet supported in terraform provider, using api directly
resource "terraform_data" "icmp_proxy" {
  input = {
    account_id = var.cloudflare_account_id
    api_token  = var.cloudflare_api_token
  }

  provisioner "local-exec" {
    command = <<-EOT
      curl -s -X PATCH \
        "https://api.cloudflare.com/client/v4/accounts/${self.input.account_id}/zerotrust/connectivity_settings" \
        -H "Authorization: Bearer ${self.input.api_token}" \
        -H "Content-Type: application/json" \
        -d '{"icmp_proxy_enabled": true}'
    EOT
  }
}

# access policy for device enrollment
resource "cloudflare_zero_trust_access_policy" "warp_enrollment" {
  account_id = var.cloudflare_account_id
  name       = "allow device enrollment"
  decision   = "allow"

  include = [
    for domain in var.allowed_email_domains : {
      email_domain = {
        domain = domain
      }
    }
  ]
}

# warp device enrollment application
resource "cloudflare_zero_trust_access_application" "warp_enrollment" {
  account_id       = var.cloudflare_account_id
  type             = "warp"
  name             = "warp device enrollment"
  session_duration = "24h"

  policies = [
    {
      id         = cloudflare_zero_trust_access_policy.warp_enrollment.id
      precedence = 1
    }
  ]
}
