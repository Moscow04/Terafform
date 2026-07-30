variable "github_token" {
  description = "GitHub personal access token (classic or fine-grained with repo + org permissions)"
  type        = string
  sensitive   = true
}

variable "github_owner" {
  description = "GitHub owner (username or organization name)"
  type        = string
}

variable "repositories" {
  description = "Map of repositories to create. Key = repo name, value = config object."
  type = map(object({
    description  = string
    visibility   = string
    has_issues   = optional(bool, true)
    auto_init    = optional(bool, true)
    default_branch = optional(string, "main")

    branch_protection = optional(object({
      pattern                                = string
      enforce_admins                         = optional(bool, true)
      allows_deletions                       = optional(bool, false)
      allows_force_pushes                    = optional(bool, false)
      require_conversation_resolution        = optional(bool, true)
      required_status_checks_strict          = optional(bool, true)
      required_status_checks_contexts        = optional(list(string), [])
      dismiss_stale_reviews                  = optional(bool, true)
      require_code_owner_reviews             = optional(bool, true)
      required_approving_review_count        = optional(number, 1)
    }))

    labels = optional(list(object({
      name        = string
      color       = string
      description = optional(string)
    })), [])
  }))
}

variable "teams" {
  description = "Map of teams to create. Key = team name, value = config object."
  type = map(object({
    description           = string
    privacy               = optional(string, "closed")
    repositories          = optional(list(string), [])
    repository_permission = optional(string, "push")
  }))
  default = {}
}
