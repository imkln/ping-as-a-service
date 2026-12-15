# Ticket 1 · Run and inspect the beta on kind

## 1. Containerize the server

Package the gRPC server so it runs independently of a developer’s machine.

## 2. Run the service on kind

Give clients a stable address that survives Pod replacement.

See [local development](../local-development.md#test-on-kind) for testing.

## Acceptance criteria

- A client can send a gRPC ping and identify the Pod that answered.
- If a Pod disappears, Kubernetes restores the desired capacity without manual intervention. Clients can still use the same address.
