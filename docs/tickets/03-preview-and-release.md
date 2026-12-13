# Ticket 3 · Preview and release changes

> Reviewers need to try a change before merging it. On-call needs to know which build is serving and stop a bad release.

## Acceptance criteria

### 1. Publish and promote an image

- A local build can be pushed to the registry and made available to kind. GitHub Actions takes over the build, checks, and publish.
- Trace a running image digest back to its tested CI commit. A pull request changing the environment’s desired image promotes that build through Argo CD.
- In a disposable environment, demonstrate automatic sync, pruning of a resource removed from Git, and self-healing of a managed setting changed in the cluster.

### 2. Give a PR its own preview on kind

- First prove one PR build can run in a separate namespace and answer gRPC pings at a local preview address.
- An ApplicationSet takes over the preview lifecycle. An eligible PR gets a preview once its image is available. A new build updates the preview, and closing the PR removes its resources and route.
- A caller can identify the version served by the preview. The shared environment keeps serving its own build while the PR changes.

### 3. Automatically stop a bad canary

- In an isolated environment, run a candidate alongside the stable version and run a gRPC smoke check against each.
- Introduce a candidate that passes readiness but consistently fails the multi-hop gRPC smoke test. A bad peer address is enough. Run the same check against the stable version to show that it still works.
- Give the candidate a small share of test traffic. Verify that Argo Rollouts automatically aborts when the candidate fails the smoke test. Use the version in the ping replies to confirm subsequent requests go to the stable version.
- Revert the failed promotion in Git so the desired version matches the stable release. Fix the candidate in a new change and verify that the same smoke test passes and the rollout completes.
