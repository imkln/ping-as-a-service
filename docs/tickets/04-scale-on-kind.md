# Ticket 4 · Scale Pods on kind

> Keep pings working during traffic spikes and planned maintenance without running extra replicas all day.

## 1. Measure capacity

Use k6 to compare gRPC throughput and latency at two fixed replica counts. Set CPU and memory requests and limits in the chart based on observed usage.

## 2. Scale with demand

Use Metrics Server and a Horizontal Pod Autoscaler to scale on CPU utilization. Set a minimum of three replicas and a maximum that fits the local cluster. Let the autoscaler control replica counts when enabled.

## 3. Protect availability during maintenance

Use a multi-node kind cluster with enough spare capacity to drain a worker. Spread replicas across workers and set a PodDisruptionBudget to keep at least two replicas available for multi-hop pings during voluntary evictions.

## Acceptance criteria

- The load test records throughput and latency for both fixed replica counts under comparable traffic.
- Sustained load raises the desired replica count and the new Pods become ready. After traffic subsides, replicas return to the minimum.
- A Helm upgrade leaves the autoscaled replica count under the autoscaler’s control.
- During a worker drain, at least two replicas remain ready and new multi-hop pings succeed. Replacement Pods become ready on the remaining workers.
