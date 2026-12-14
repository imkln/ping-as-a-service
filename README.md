# Ping as a Service

We sell Peer-to-Peer as a Service (PtPaaS). Customers pay us to get messages from one server to another. After our last release, every server was running, but none could deliver a message. The Enterprise Release Assurance Program recorded 100% availability.

We built Ping as a Service (PaaS), a gRPC simulator to test those handoffs without deploying a whole application. Each ping visits a minimum number of servers, then has a chance of going one hop farther until it stops or hits the limit. The reply lists where it went. The beta was wildly successful. Two teams used it voluntarily, exceeding our annual adoption target by 100%.

Leadership made a passing simulation mandatory for every release. If our pretend requests stop working, the company stops shipping real software. Your assignment is to make Ping as a Service production-ready on Kubernetes.

## About the project

PtPaaS is an exaggerated company story for a Kubernetes learning project. You’ll take a gRPC service from a local kind cluster to production-like EKS, using Helm and Argo CD for GitOps and practicing PR previews, canary rollbacks, logging, metrics, autoscaling, and cluster upgrades.

- [`src/ping/`](src/ping/) contains the gRPC service, client, and protocol. Any instance can forward a ping to a peer. The reply lists the request ID and each instance and version visited.
- [`docs/tickets/`](docs/tickets/) contains the engineering backlog. Each ticket delivers a related piece of the system and gives you checkpoints with acceptance criteria. You work out the commands and implementation.

See [local development](docs/local-development.md) to run the ping service on your machine.

## Product tickets

Tickets 1–4 run locally on kind. Tickets 5–7 use billable AWS resources. Recreate the EKS environment for each session and tear it down afterward.

| Ticket | What ships | Status | Tools |
| --- | --- | --- | --- |
| [1. Run and inspect the beta on kind](docs/tickets/01-run-on-kind.md) | A containerized gRPC service reachable through a Kubernetes Service, with Pod replacement verified. | Released | Docker, kind, kubectl |
| [2. Package the ping service with Helm](docs/tickets/02-package-with-helm.md) | One Deployment with three replicas, DNS peer discovery and gRPC readiness checks in a Helm chart. | Released | Helm, kind |
| [3. Diagnose a failed ping](docs/tickets/03-diagnose-failures.md) | Searchable logs, a metrics dashboard and alerts for failed pings. | Planned | OpenTelemetry Collector, Loki, Prometheus, Grafana |
| [4. Scale Pods on kind](docs/tickets/04-scale-on-kind.md) | Pod autoscaling under load, resource limits and disruption budgets for worker maintenance. | Planned | kind, Metrics Server, k6 |
| [5. Deploy to EKS](docs/tickets/05-deploy-to-eks.md) | A merge to main deploys a tested image to EKS behind an authenticated gRPC endpoint. | Planned | Terraform, Amazon EKS, Amazon ECR, GitHub Actions, Argo CD |
| [6. Preview and release changes](docs/tickets/06-preview-and-release.md) | Isolated PR previews and automatic canary aborts when multi-hop pings fail. | Planned | GitHub Actions, Argo CD, Argo Rollouts |
| [7. Scale and upgrade EKS](docs/tickets/07-operate-eks.md) | Workers that scale with demand and a verified cluster upgrade. | Planned | Amazon EKS, Karpenter, Terraform, k6 |
