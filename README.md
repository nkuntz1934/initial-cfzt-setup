# initial-cfzt-setup

terraform configuration for bootstrapping a cloudflare zero trust organization

## security warning

never commit terraform.tfvars or terraform.tfstate files - they contain sensitive credentials

## features

- zero trust organization creation
- warp device enrollment with email domain restrictions
- default device profile with masque tunnel protocol
- split tunnel configuration (include mode) with private subnet and cloudflare cgnat ranges
- gateway proxy enabled for tcp, udp, and icmp

## requirements

- terraform >= 1.0.0
- cloudflare provider ~> 5.0
- cloudflare api token with zero trust write and access apps and policies write permissions
- curl (for icmp proxy configuration)

## deployment

clone and configure:

```bash
git clone https://github.com/nkuntz1934/initial-cfzt-setup.git
cd initial-cfzt-setup
cp terraform.tfvars.example terraform.tfvars
```

edit terraform.tfvars with your actual values then deploy:

```bash
terraform init
terraform plan
terraform apply
```

## usage as module

```hcl
module "zerotrust" {
  source = "github.com/nkuntz1934/initial-cfzt-setup"

  cloudflare_account_id = "your-account-id"
  cloudflare_api_token  = "your-api-token"
  team_name             = "your-team-name"
  private_subnet        = "10.0.0.0/8"
  allowed_email_domains = ["example.com"]
}
```

## variables

| name | type | required | description |
|------|------|----------|-------------|
| cloudflare_account_id | string | yes | cloudflare account id |
| cloudflare_api_token | string | yes | api token with zero trust permissions |
| team_name | string | yes | zero trust team name (becomes auth domain) |
| private_subnet | string | yes | private network cidr for split tunnel include |
| allowed_email_domains | list(string) | yes | email domains permitted for device enrollment |
| organization_name | string | no | display name for organization (defaults to team_name) |
| additional_include_subnets | list(string) | no | additional cidrs for split tunnel include |

## outputs

| name | description |
|------|-------------|
| team_domain | zero trust auth domain |
| included_routes | cidrs routed through warp tunnel |

## notes

- icmp proxy is configured via api call (terraform_data resource) as the provider doesnt support it yet
- split tunnel uses include mode with cloudflare cgnat ranges (100.96.0.0/12, 100.80.0.0/16) automatically added
- device enrollment uses one-time pin by default, configure identity providers separately if needed

## license

mit
