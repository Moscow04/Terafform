provider "github" {
  token = var.github_token
  owner = var.github_owner
}

resource "github_repository" "this" {
  for_each = var.repositories

  name        = each.key
  description = each.value.description
  visibility  = each.value.visibility

  has_issues      = try(each.value.has_issues, true)
  has_discussions = try(each.value.has_discussions, false)
  has_wiki        = try(each.value.has_wiki, false)

  allow_merge_commit     = try(each.value.allow_merge_commit, true)
  allow_squash_merge     = try(each.value.allow_squash_merge, true)
  allow_rebase_merge     = try(each.value.allow_rebase_merge, true)
  delete_branch_on_merge = try(each.value.delete_branch_on_merge, true)

  auto_init = try(each.value.auto_init, true)
}

resource "github_branch_default" "this" {
  for_each = var.repositories

  repository = github_repository.this[each.key].name
  branch     = try(each.value.default_branch, "main")
}

resource "github_branch_protection" "this" {
  for_each = {
    for name, repo in var.repositories :
    name => repo
    if try(repo.branch_protection, null) != null
  }

  repository_id = github_repository.this[each.key].node_id

  pattern                         = each.value.branch_protection.pattern
  enforce_admins                  = try(each.value.branch_protection.enforce_admins, true)
  allows_deletions                = try(each.value.branch_protection.allows_deletions, false)
  allows_force_pushes             = try(each.value.branch_protection.allows_force_pushes, false)
  require_conversation_resolution = try(each.value.branch_protection.require_conversation_resolution, true)

  required_status_checks {
    strict   = try(each.value.branch_protection.required_status_checks_strict, true)
    contexts = try(each.value.branch_protection.required_status_checks_contexts, [])
  }

  required_pull_request_reviews {
    dismiss_stale_reviews           = try(each.value.branch_protection.dismiss_stale_reviews, true)
    require_code_owner_reviews      = try(each.value.branch_protection.require_code_owner_reviews, true)
    required_approving_review_count = try(each.value.branch_protection.required_approving_review_count, 1)
  }
}

resource "github_team" "this" {
  for_each = var.teams

  name        = each.key
  description = each.value.description
  privacy     = try(each.value.privacy, "closed")
}

resource "github_team_repository" "this" {
  for_each = local.team_repos

  team_id    = github_team.this[each.value.team_name].id
  repository = github_repository.this[each.value.repo_name].name
  permission = each.value.permission
}

resource "github_issue_label" "this" {
  for_each = local.labels

  repository = github_repository.this[each.value.repo_name].name
  name       = each.value.label_name
  color      = each.value.color
  description = try(each.value.description, "")
}
