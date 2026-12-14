# Ticket 2 · Package the ping service with Helm

## 1. Forward pings between Pods

Forwarding through `ping-service` could send a ping back to the same Pod. Add a headless Service so DNS lists individual Pod IPs and the server can choose another replica.

Run three replicas with gRPC readiness probes. Give each Pod the headless Service name and its own IP through the [ping settings](../local-development.md#ping-configuration).

## 2. Package the deployment with Helm

Package the Deployment and both Services in one chart so each environment can set its own image version, replica count and hop settings without copying manifests.

## Acceptance criteria

- With the default settings, a ping through `ping-service` returns two to four visits. No two consecutive visits name the same Pod.
- After scaling up or down, DNS lists the ready Pod IPs without requiring a restart of the remaining replicas.
- A Pod that fails its readiness probe drops out of peer discovery and reappears when ready.
- Changing the hop limits through Helm values changes the number of visits without editing the templates.
