output "repository_urls" {
  description = "HTTPS URLs of all created repositories"
  value = {
    for name, repo in github_repository.this : name => repo.http_clone_url
  }
}

output "repository_ssh_urls" {
  description = "SSH URLs of all created repositories"
  value = {
    for name, repo in github_repository.this : name => repo.ssh_clone_url
  }
}

output "team_ids" {
  description = "IDs of all created teams"
  value = {
    for name, team in github_team.this : name => team.id
  }
}
