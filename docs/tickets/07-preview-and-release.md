# Ticket 7 · Preview and release changes

## 1. Preview pull requests

Give each pull request targeting `main` its own temporary namespace. Reviewers can test the latest commit on the source branch without changing production.

Use Karpenter to add capacity when concurrent previews outgrow the existing workers.

## 2. Isolate preview traffic

Namespaces alone do not isolate network traffic. Use Kubernetes NetworkPolicies to keep ping requests within each environment.

## 3. Release to production

A merge to `main` starts a canary release in `prod`. Send a small share of traffic to the new version until it proves it can relay pings.

## Acceptance criteria

- Opening a pull request creates a preview. New commits update only that preview. Closing or merging the pull request removes its namespace.
- Preview Pods can complete a multi-hop ping in their own environment but cannot reach production or another preview. Prometheus can still collect metrics.
- When preview Pods cannot fit on existing nodes, Karpenter provisions suitable instances within the configured limits and removes idle nodes after previews close.
- If a canary passes readiness but fails multi-hop pings, traffic automatically returns to the stable release.
- Git reflects the deployed version after recovery. A healthy replacement reaches all users.
- Temporary cloud resources are removed after testing.
