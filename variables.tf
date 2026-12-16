variable "machine_learning_compute_instances" {
  description = <<EOT
Map of machine_learning_compute_instances, attributes below
Required:
    - machine_learning_workspace_id
    - name
    - virtual_machine_size
Optional:
    - authorization_type
    - description
    - local_auth_enabled
    - node_public_ip_enabled
    - subnet_resource_id
    - tags
    - assign_to_user (block):
        - object_id (optional)
        - tenant_id (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - ssh (block):
        - public_key (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    machine_learning_workspace_id = string
    name                          = string
    virtual_machine_size          = string
    authorization_type            = optional(string)
    description                   = optional(string)
    local_auth_enabled            = optional(bool)
    node_public_ip_enabled        = optional(bool)
    subnet_resource_id            = optional(string)
    tags                          = optional(map(string))
    assign_to_user = optional(object({
      object_id = optional(string)
      tenant_id = optional(string)
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    ssh = optional(object({
      public_key = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        can(regex("^[a-zA-Z][a-zA-Z0-9-]{3,24}$", v.name))
      )
    ])
    error_message = "It can include letters, digits and dashes. It must start with a letter, end with a letter or digit, and be between 3 and 24 characters in length."
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        can(regex("^(/[^/]+/[^/]+)+$", v.machine_learning_workspace_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        v.authorization_type == null || (contains(["personal"], v.authorization_type))
      )
    ])
    error_message = "must be one of: \"personal\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        v.assign_to_user == null || (v.assign_to_user.tenant_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.assign_to_user.tenant_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        v.assign_to_user == null || (v.assign_to_user.object_id == null || (length(v.assign_to_user.object_id) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        v.subnet_resource_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.subnet_resource_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_instances : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

