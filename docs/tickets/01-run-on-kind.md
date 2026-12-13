# Ticket 1 · Run and inspect the beta on kind

> The beta ran on somebody’s laptop. Get it running in Kubernetes and verify how the Service behaves when a Pod disappears.

See [local development](../local-development.md#test-on-kind) for testing the Service on kind.

## 1. Build the ping image

Write a Dockerfile for the supplied gRPC ping server. Build the image and check that the server answers a ping when run as a container.

## 2. Deploy to kind

Create a local kind cluster and make the image available to it. Use plain Kubernetes manifests to run two replicas in a Deployment and give it a Service that a client inside the cluster can reach.

## Acceptance criteria

- The kind node reports `Ready`, and the ping Deployment has two ready replicas.
- A gRPC request sent through the Service from inside the cluster succeeds and identifies the ping Pod that handled it.
- Delete one ping Pod and confirm the Deployment returns to two ready replicas.
