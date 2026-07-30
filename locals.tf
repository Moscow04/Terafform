locals {
  labels = merge([
    for repo_name, repo_config in var.repositories : {
      for label in try(repo_config.labels, []) :
      "${repo_name}:${label.name}" => {
        repo_name   = repo_name
        label_name  = label.name
        color       = label.color
        description = try(label.description, null)
      }
    }
  ]...)

  team_repos = flatten([
    for team_name, team_config in var.teams : [
      for repo_name in try(team_config.repositories, []) : {
        team_name  = team_name
        repo_name  = repo_name
        permission = try(team_config.repository_permission, "push")
      }
    ]
  ])
}
