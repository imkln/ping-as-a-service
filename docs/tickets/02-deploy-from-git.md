# Ticket 2 · Package and deploy from Git

> Ship the full multi-hop ping path. Another engineer should be able to deploy the same setup from Git.

## Acceptance criteria

### 1. Deploy the full ping path with plain manifests

- Two instances of the same ping image run on kind. Each workload has its own Service and reaches the other via its Service name. A ping sent to either Service returns at least two visits. Both workloads log the same request ID.
- Workloads have resource requests and gRPC readiness checks.
- Make one ping instance fail readiness while its process still runs. Check the endpoint readiness and the result of a ping that needs that peer. Restore readiness and verify the request path recovers.

### 2. Package the working manifests with Helm

- The Helm chart renders the same workloads and Services as the plain manifests. Image versions, replica counts, and ping settings are configurable.
- A release in a fresh namespace serves the same multi-hop request. Its peer traffic stays within that environment.

### 3. Hand deployment over to Argo CD

- A fresh kind cluster can be bootstrapped from checked-in configuration. Argo CD reads the chart and environment values from Git.
- A version change in Git results in Pods serving that version. Reverting the Git change restores the previous version and the ping still works.
