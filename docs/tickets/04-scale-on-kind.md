# Ticket 4 · Scale Pods on kind

## 1. Measure capacity

Find how much traffic the service can handle before latency rises.

## 2. Adapt to demand

Set resource requests and limits based on measured usage. Autoscale replicas as demand changes.

## 3. Maintain availability

Spread replicas across workers and limit how many can be disrupted during maintenance.

## Acceptance criteria

- Load measurements show how replica count affects throughput, latency and resource use.
- Capacity increases under sustained load and falls as demand subsides. Routine deployments preserve autoscaling.
- Multi-hop pings continue to succeed while a worker drains and its workloads move elsewhere.
