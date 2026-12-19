variable "app_name" {
  description = "Name prefix for the state bucket and deployment role."
  type        = string
}

variable "github_repository" {
  description = "Repository as it appears in the GitHub OIDC subject, including IDs when present."
  type        = string
}

variable "github_branch" {
  description = "Branch allowed to assume the deployment role."
  type        = string
}
