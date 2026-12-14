# Ticket 7 · Scale and upgrade EKS

> A traffic spike can leave Pods waiting for capacity. Add workers on demand and keep the service available as nodes are replaced.

## 1. Scale worker capacity

Use k6 to drive replica demand beyond the initial workers’ capacity. Compare desired and ready replicas with scheduling events. Configure Karpenter with bounded capacity and repeat the same load test.

## 2. Upgrade the cluster

Check compatibility across the control plane, add-ons, controllers and workers. Rehearse a supported EKS version upgrade through the infrastructure workflow while monitoring pings and Pod disruptions.

## Acceptance criteria

- Scheduling events explain why additional replicas initially remain pending.
- Under the same load, Karpenter provisions workers and the waiting Pods become ready. Surplus workers are removed after demand drops.
- The control plane and workers reach the intended versions. Multi-hop pings over TLS, Argo CD sync and telemetry still work.
- Teardown removes the temporary cluster and all workers, including those created by Karpenter.
