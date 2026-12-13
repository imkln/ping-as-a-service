# Ping as a Service

We sell Peer-to-Peer as a Service (PtPaaS). Customers pay us to get messages from one server to another. After our last release, every server was running, but none could deliver a message. The Enterprise Release Assurance Program recorded 100% availability.

We built Ping as a Service (PaaS), a gRPC simulator to test those handoffs without deploying a whole application. Each ping visits a minimum number of servers, then has a chance of going one hop farther until it stops or hits the limit. The reply lists where it went. The beta was wildly successful. Two teams used it voluntarily, exceeding our annual adoption target by 100%.

Leadership made a passing simulation mandatory for every release. If our pretend requests stop working, the company stops shipping real software. Your assignment is to make Ping as a Service production-ready on Kubernetes.

## About the project

PtPaaS is an exaggerated company story for a Kubernetes learning project. You’ll take a gRPC service from a local kind cluster to production-like EKS, using Helm and Argo CD for GitOps and practicing PR previews, canary rollbacks, logging, metrics, autoscaling, and recovery.

- [`src/ping/`](src/ping/) contains the gRPC service, client, and protocol. Any instance can forward a ping to a peer. The reply lists the request ID and each instance and version visited.
- [`docs/tickets/`](docs/tickets/) contains the engineering backlog. Each ticket delivers a related piece of the system and gives you checkpoints with acceptance criteria. You work out the commands and implementation.

See [local development](docs/local-development.md) to run the ping service on your machine.

## Product tickets

| Ticket | What ships | Status | Tools |
| --- | --- | --- | --- |
| [1. Run and inspect the beta on kind](docs/tickets/01-run-on-kind.md) | A containerized gRPC service reachable through a Kubernetes Service, with Pod replacement verified. | Released | Docker, kind, kubectl |
| [2. Package and deploy from Git](docs/tickets/02-deploy-from-git.md) | Multi-hop pings between two Services, gRPC readiness checks, and deployment from Git. | Planned | Helm, Argo CD |
| [3. Preview and release changes](docs/tickets/03-preview-and-release.md) | CI-built images, disposable PR environments, and an automatic canary abort when the smoke test fails. | Planned | GitHub Actions, Argo CD |
| [4. Diagnose a failed ping](docs/tickets/04-diagnose-failures.md) | Centralized logs, a metrics dashboard, and alerts. Follow a failed ping across Pods by request ID. | Planned | OpenTelemetry Collector, Prometheus, Loki, Grafana |
| [5. Recover after cluster loss](docs/tickets/05-recover-after-cluster-loss.md) | A fresh kind cluster rebuilt from Git with historical ping logs recovered from off-cluster backup. | Planned | kind, Argo CD, Loki |
| [6. Run and scale on EKS](docs/tickets/06-run-on-eks.md) | An EKS deployment with authenticated gRPC, Pod and node autoscaling, a rehearsed upgrade, and verified teardown. | Planned | Amazon EKS, Terraform, GitHub Actions, Argo CD, k6, Karpenter |
