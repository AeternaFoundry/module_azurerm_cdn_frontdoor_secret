variable "cdn_frontdoor_secrets" {
  description = <<EOT
Map of cdn_frontdoor_secrets, attributes below
Required:
    - cdn_frontdoor_profile_id
    - name
    - secret (block):
        - customer_certificate (required, block):
            - key_vault_certificate_id (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    cdn_frontdoor_profile_id = string
    name                     = string
    secret = object({
      customer_certificate = list(object({
        key_vault_certificate_id = string
      }))
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_secrets : (
        length(v.secret.customer_certificate) >= 1
      )
    ])
    error_message = "Each customer_certificate list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_secrets : (
        can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,258}[a-zA-Z0-9]$", v.name))
      )
    ])
    error_message = "must be between 2 and 260 characters in length, must begin with a letter or number, end with a letter or number and contain only letters, numbers and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_secrets : (
        can(regex("^(/[^/]+/[^/]+)+$", v.cdn_frontdoor_profile_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

