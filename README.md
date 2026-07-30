# GitHub Infrastructure as Code — Terraform

Terraform configuration to manage GitHub resources — repositories, teams, branch protection, and issue labels — as code.

## Architecture

```
┌──────────────────────────────────────────────────┐
│                  Terraform                       │
│   ┌─────────────┐   ┌──────────┐   ┌──────────┐ │
│   │   Provider   │   │ Resources│   │  State   │ │
│   │ integrations │──▶│  repos   │──▶│ .tfstate │ │
│   │ /github v6.x │   │  teams   │   │ (local)  │ │
│   └─────────────┘   │  labels  │   └──────────┘ │
│                     └──────────┘                │
└──────────────────────┬───────────────────────────┘
                       │ HTTPS API
                       ▼
              ┌─────────────────┐
              │     GitHub      │
              │  (github.com)   │
              └─────────────────┘
```

### What each file does

| File | Purpose |
|------|---------|
| `versions.tf` | Locks Terraform >= 1.5 and the GitHub provider ~> 6.0 |
| `main.tf` | Defines all resources: repos, branch rules, teams, labels |
| `variables.tf` | Declares typed input variables with descriptions |
| `locals.tf` | Computed values (flattens team-repo mappings, merges labels) |
| `outputs.tf` | Prints repo URLs and team IDs after apply |
| `terraform.tfvars` | **Your real values** — gitignored, never committed |
| `terraform.tfvars.example` | Example you copy and fill in |
| `.gitignore` | Prevents secrets and state files from being tracked |

### Resources created

| Resource | Purpose | Condition |
|----------|---------|-----------|
| `github_repository` | Creates a repo (public/private) | Always, per entry in `repositories` |
| `github_branch_default` | Sets default branch (e.g. `main`) | Always |
| `github_branch_protection` | Requires PR reviews, status checks | Only if `branch_protection` is set |
| `github_team` | Creates a team inside the org | Per entry in `teams` |
| `github_team_repository` | Grants team access to repos | Per `repositories` list on each team |
| `github_issue_label` | Creates repo-scoped issue labels | Per `labels` list on each repo |

## Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| [Terraform](https://developer.hashicorp.com/terraform/downloads) | >= 1.5 | `choco install terraform` on Windows |
| GitHub token | — | [Create a classic PAT](https://github.com/settings/tokens) with `repo` and `admin:org` scopes |

## Quick start

```powershell
# 1. Clone or enter the project
cd path/to/this/folder

# 2. Copy the example vars file
cp terraform.tfvars.example terraform.tfvars

# 3. Edit terraform.tfvars — set your token and owner
notepad terraform.tfvars

# 4. Initialize Terraform (downloads the GitHub provider)
terraform init

# 5. Preview what will be created
terraform plan

# 6. Apply (type "yes" when prompted)
terraform apply
```

After `apply` completes, run `terraform output` to see the repo URLs.

## Workflow diagram

```
terraform init  ──▶  Downloads github provider (6.x)
       │
       ▼
terraform plan  ──▶  Shows diff (dry run, no changes made)
       │
       ▼
terraform apply ──▶  Creates/updates resources on GitHub
       │
       ▼
terraform output ──▶  Prints repo URLs + team IDs
```

## State management

By default, state is stored in a local `terraform.tfstate` file. For teams, move state to a remote backend:

```hcl
# Add to versions.tf
terraform {
  backend "s3" {
    bucket = "my-terraform-state"
    key    = "github/terraform.tfstate"
    region = "us-east-1"
  }
}
```

Popular backends: S3 (+ DynamoDB for locking), Azure Storage, GCS, Terraform Cloud.

## Cleanup

To delete everything Terraform created:

```powershell
terraform destroy
```

This removes all repos, teams, and labels. **This is irreversible.**

## Security

- **Never commit `terraform.tfvars`** — it contains your GitHub token (the `.gitignore` prevents this).
- Store the token in an environment variable instead of the file:
  ```powershell
  $env:TF_VAR_github_token="ghp_..."
  terraform apply
  ```
- For production, use a secrets manager or CI/CD variables (GitHub Actions secrets, Azure Key Vault, etc.).

## CI/CD with GitHub Actions

Push changes to this repo using automated deployments:

```yaml
# .github/workflows/deploy.yml
name: Terraform
on: [push]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.9
      - run: terraform init
      - run: terraform apply -auto-approve
        env:
          TF_VAR_github_token: ${{ secrets.GH_TOKEN }}
```
