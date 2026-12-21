# Ticket 6 · Deploy applications with GitOps

## 1. Publish tested images

Use GitHub Actions to test ping and publish a versioned image to Amazon ECR on merge.

## 2. Deploy ping and monitoring

Automate Argo CD setup on EKS so a fresh cluster picks up both Helm configurations from Git. Have the release workflow record each tested image in Git.

## Acceptance criteria

- A passing merge reaches EKS automatically. The running image identifies its commit, and failed tests block deployment.
- A multi-hop ping succeeds through the deployed Service.
- Grafana shows ping metrics, logs and traces. Configuration updates preserve historical logs.
- Argo CD applies Git reverts, corrects drift and removes obsolete managed resources without affecting unrelated workloads.
