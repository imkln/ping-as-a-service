# Ticket 7 · Preview and release changes

## 1. Preview pull requests

Give each pull request targeting `main` its own temporary namespace. Reviewers can test the latest commit on the source branch without changing production.

Use Cluster Autoscaler to scale the managed node group when concurrent previews outgrow the existing workers.

## 2. Release to production

A merge to `main` starts a canary release in `prod`. Send a small share of traffic to the new version until it proves it can relay pings.

## Acceptance criteria

- Opening a pull request creates a preview. New commits update only that preview. Closing or merging the pull request removes its namespace.
- Each preview can complete a multi-hop ping and report metrics to Prometheus.
- When preview Pods cannot fit on existing nodes, the node group grows within its configured limits. It scales back down when the extra capacity is no longer needed.
- If a canary passes readiness but fails multi-hop pings, traffic automatically returns to the stable release.
- Git reflects the deployed version after recovery. A healthy replacement reaches all users.
- Temporary cloud resources are removed after testing.
