# Ping as a Service

We sell Peer-to-Peer as a Service (PtPaaS). Customers pay us to get messages from one server to another. After our last release, every server was running, but none could deliver a message. The Enterprise Release Assurance Program recorded 100% availability.

We built Ping as a Service (PaaS), a gRPC simulator to test those handoffs without deploying a whole application. Each ping visits a minimum number of servers, then has a chance of going one hop farther until it stops or hits the limit. The reply lists where it went. The beta was wildly successful. Two teams used it voluntarily, exceeding our annual adoption target by 100%.

Leadership made a passing simulation mandatory for every release. If our pretend requests stop working, the company stops shipping real software. Your assignment is to make Ping as a Service production-ready on Kubernetes.

## About the project

This project is an introduction to building and operating a production-like Kubernetes environment on Amazon EKS.

It starts with deploying a simple gRPC service to a local kind cluster and progresses through infrastructure provisioning with Terraform, CI/CD with GitHub Actions, GitOps with Helm and Argo CD, observability with OpenTelemetry and Grafana, load testing, autoscaling, pull request environments, canary deployments and automated rollbacks.

## Architecture

The ping service simulates a chain of gRPC calls between replicas. Each request visits a configurable number of Pods and returns the route it took.

```mermaid
sequenceDiagram
    participant Client
    participant A as Pod A
    participant B as Pod B
    participant C as Pod C
    Client->>A: Ping via ping-service
    A->>B: Relay
    B->>C: Relay
    C-->>B: C
    B-->>A: B → C
    A-->>Client: A → B → C
```

[Ping service](src/ping/README.md) · [Local development](docs/local-development.md)

## Product tickets

Tickets 1–4 run locally on kind. Tickets 5–8 deploy on AWS.

| Ticket | What ships | Status | Tools |
| --- | --- | --- | --- |
| [1. Run and inspect the beta on kind](docs/tickets/01-run-on-kind.md) | A Docker image, a Deployment with gRPC readiness probes, and a stable ClusterIP Service that survives Pod replacement. | Released | Docker, kind, kubectl |
| [2. Package the ping service with Helm](docs/tickets/02-package-with-helm.md) | A Helm chart for replica count, image and ping behavior, plus DNS peer discovery through a headless Service. | Released | Helm, kind |
| [3. Diagnose a failed ping](docs/tickets/03-diagnose-failures.md) | Failure injection and a Grafana dashboard with request rates, errors, latency, resource usage, logs and distributed traces. | Released | OpenTelemetry, Loki, Prometheus, Tempo, Grafana |
| [4. Scale Pods on kind](docs/tickets/04-scale-on-kind.md) | Load tests, resource requests and limits, CPU-based Pod autoscaling, topology spread constraints and a Pod disruption budget. | Released | kind, Metrics Server, k6 |
| [5. Provision EKS](docs/tickets/05-provision-eks.md) | Automated creation and teardown of an EKS cluster with networking, ready workers and Kubernetes system Pods. | Released | Terraform, Amazon EKS, GitHub Actions |
| [6. Deploy applications with GitOps](docs/tickets/06-deploy-from-git.md) | GitHub Actions tests ping and publishes versioned images to ECR. Argo CD deploys ping and monitoring from Git. Clients access ping over authenticated gRPC with TLS. | Planned | GitHub Actions, Amazon ECR, Helm, Argo CD |
| [7. Preview and release changes](docs/tickets/07-preview-and-release.md) | Isolated pull request environments and canary releases that automatically roll back traffic when multi-hop pings fail. | Planned | GitHub Actions, Argo CD, Argo Rollouts |
| [8. Scale and upgrade EKS](docs/tickets/08-operate-eks.md) | Node autoscaling and control plane and worker upgrades that preserve service availability and telemetry. | Planned | Amazon EKS, Karpenter, Terraform, k6 |
