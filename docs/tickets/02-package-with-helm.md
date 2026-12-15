# Ticket 2 · Package the ping service with Helm

## 1. Connect the replicas

Let each Pod discover available peers and forward a ping to another replica.

## 2. Package the service with Helm

Let environments share a chart while choosing their own build, capacity and ping behavior.

## Acceptance criteria

- Each ping stays within the configured hop limits and never visits the same Pod twice in a row.
- Ready replicas join the peer pool automatically. Unavailable replicas drop out.
- Releases can vary the build, replica count and ping behavior without editing the chart.
