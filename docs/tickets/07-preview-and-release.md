# Ticket 7 · Preview and release changes

## 1. Preview pull requests

Give reviewers a place to try each change without affecting the shared service. Use Karpenter to choose and provision extra nodes based on preview Pod requirements.

## 2. Isolate preview traffic

Namespaces alone do not isolate network traffic. Use Kubernetes NetworkPolicies to keep ping requests within each environment.

## 3. Limit release failures

Expose a new build to a small share of traffic until it proves it can relay pings.

## Acceptance criteria

- Each eligible pull request gets a private preview that tracks new commits and disappears when the request closes.
- Preview Pods can complete a multi-hop ping in their own environment but cannot reach the shared ping service or another preview. Prometheus can still collect metrics.
- When preview Pods cannot fit on existing nodes, Karpenter provisions suitable instances within the configured limits and removes idle nodes after previews close.
- If a canary passes readiness but fails multi-hop pings, traffic automatically returns to the stable release.
- Git reflects the deployed version after recovery. A healthy replacement reaches all users.
- Temporary cloud resources are removed after testing.
