# Ticket 3 · Diagnose a failed ping

A ping can fail while every Pod reports ready. On-call needs to know how widespread the failure is and where it started.

## 1. Centralize logs in Loki

Make logs from all ping replicas searchable by request ID, even after a Pod is replaced.

## 2. Measure service health with Prometheus

Track how often client requests fail or slow down and how much capacity the service uses.

## 3. Trace pings with Tempo

Show the path of a ping across Pods and how long each hop took.

## 4. Investigate failures in Grafana

Bring metrics, traces and logs together in a dashboard for on-call.

## Acceptance criteria

- Request counts match client traffic, regardless of how many hops each ping makes.
- The dashboard shows request rate, errors and latency alongside Pod and node CPU and memory usage.
- After a Pod is replaced, on-call can still identify the failing hop and its original gRPC error.
- A failed trace links to the logs for the same request.
