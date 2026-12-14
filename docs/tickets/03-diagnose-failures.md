# Ticket 3 · Diagnose a failed ping

> All replicas can be ready while a relay fails. Give on-call a way to find the failed hop and see how many requests are affected.

## 1. Trace a ping through the logs

Use the request ID to follow a ping across Pod logs. Include the peer, version and gRPC status so a failed relay can be traced back to the server that attempted it.

## 2. Collect logs and metrics on kind

Collect logs with OpenTelemetry Collector and store them in Loki. Use Prometheus to track request rate, errors, latency and resource usage. Keep request IDs in logs so each ping doesn’t create a new metric series.

## 3. Set up Grafana

Provision the data sources, a dashboard and an alert for sustained ping failures using local configuration in the repository.

## Acceptance criteria

- A failed ping’s request ID leads to the failed hop and gRPC status in Loki, even after the Pod is replaced.
- Prometheus reports the expected counts for a known batch of successful and failed requests.
- Grafana shows request rate, errors and latency alongside Pod and node CPU and memory usage.
- Sustained relay failures trigger the alert while all replicas remain ready. The alert clears after successful traffic resumes.
