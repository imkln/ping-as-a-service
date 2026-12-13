# Ticket 4 · Diagnose a failed ping

> The Pods are ready, but acknowledgments aren’t coming back. Give on-call a way to follow a request and find how widely the failure affected traffic.

## Acceptance criteria

### 1. Follow a test ping

- Send a gRPC ping with the client. A successful result shows its request ID and ordered visits. A failed result shows the request ID and gRPC status.
- Reproduce a failed relay while the entry Pod stays ready. Use the same request ID in Pod logs to find the failed hop.

### 2. Collect logs and metrics on kind

- OpenTelemetry Collector, Prometheus, Loki, and Grafana are deployed from Git. Find the same request ID in Loki and compare Prometheus request metrics with a short batch of known successful and failed requests.
- Collect node CPU and memory from an infrastructure metrics source so you can compare ping errors with resource usage.

### 3. Provision a Grafana view and alert

- Grafana data sources, a ping dashboard, and an alert rule are provisioned from Git. The dashboard shows request rate, errors, latency, and resource usage.
- Repeat the ready-but-failing relay incident. The dashboard shows the error spike. The alert fires and clears when the working configuration is restored.
