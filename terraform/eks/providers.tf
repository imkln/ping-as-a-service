provider "aws" {
  default_tags {
    tags = { Project = var.app_name }
  }
}
