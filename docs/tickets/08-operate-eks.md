# Ticket 8 · Scale and upgrade EKS

## 1. Scale worker capacity

Keep up with demand when the existing workers run out of room for more Pods.

## 2. Upgrade EKS

Keep the service and its monitoring available throughout a cluster upgrade.

## Acceptance criteria

- When Pods are waiting for capacity, the cluster adds workers within the configured limits. Surplus workers leave when demand falls.
- Secure pings, deployment sync and telemetry keep working through a control plane and worker upgrade.
- Teardown removes the cluster and all workers, including those added automatically.
