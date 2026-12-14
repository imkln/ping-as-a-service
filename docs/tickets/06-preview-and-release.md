# Ticket 6 · Preview and release changes

> Reviewers need to try a build before merging it. A release that passes readiness but breaks multi-hop pings should stop automatically.

## 1. Isolate PR builds on EKS

Give one PR build its own namespace and authenticated gRPC route over TLS. Enforce NetworkPolicy so peers can communicate within the preview while unrelated namespaces cannot reach them directly. Use an Argo CD ApplicationSet to manage previews as PRs change.

## 2. Gate promotion on a working ping

Run the candidate alongside the stable version. Give it a small share of traffic and use Argo Rollouts to check multi-hop pings against each version separately. Use a candidate with an invalid peer DNS name to produce a repeatable failure while readiness stays healthy.

## Acceptance criteria

- Opening an eligible PR creates a preview once its image is available. A new commit updates the served version without changing the shared release.
- Preview pings stay within their namespace. Closing the PR removes its route and resources.
- When only the candidate fails the smoke check, the rollout aborts automatically. New requests reach the stable version, as shown in ping replies.
- Reverting the failed promotion in Git restores the stable desired version. A corrected build passes the same check and reaches full traffic.
- The temporary EKS environment is torn down after verification.
