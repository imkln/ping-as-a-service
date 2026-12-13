# Ticket 5 · Recover after cluster loss

> A fresh cluster can serve a new ping. On-call also needs the logs from the requests it was investigating.

## Acceptance criteria

### 1. Back up ping logs

- Verify a known request is searchable by ID in Loki after the ping Pod is replaced.
- Back up the log store after one request, then send a second request. Restore the backup into an isolated environment and check which request IDs are available.
- The regular backup schedule and restore workflow are versioned. Backup copies survive deletion of the kind cluster. Local storage outside the cluster is sufficient for this exercise.

### 2. Recover on a replacement kind cluster

- Recreate the cluster and bootstrap Argo CD with the checked-in setup. Git restores the workloads, routes, and telemetry configuration.
- Restore the selected backup. Verify that Loki returns the saved request and receives logs for a new ping. Record what happened to the request made after backup, the elapsed recovery time, and what had to survive outside Kubernetes.
