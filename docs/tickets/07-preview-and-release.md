# Ticket 7 · Preview and release changes

## 1. Preview pull requests

Give reviewers a place to try each change without affecting the shared service.

## 2. Limit release failures

Expose a new build to a small share of traffic until it proves it can relay pings.

## Acceptance criteria

- Each eligible pull request gets a private preview that tracks new commits, keeps traffic isolated and disappears when the request closes.
- If a canary passes readiness but fails multi-hop pings, traffic automatically returns to the stable release.
- Git reflects the deployed version after recovery. A healthy replacement reaches all users.
- Temporary cloud resources are removed after testing.
