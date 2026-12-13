# Ticket 6 · Run and scale on EKS

> Run the finished stack on a shared, production-like cluster for one verification window. Then turn it off.

This is the final lab and the only ticket that provisions AWS infrastructure. Have a suitable AWS account, permission to create billable resources, and a DNS name for the TLS checks. Plan the teardown before creating the environment.

## Acceptance criteria

### 1. Provision and deploy from Git

- Terraform defines the network, EKS cluster, managed add-ons, IAM, and supporting AWS resources. GitHub Actions runs reviewed Terraform plans with remote state and AWS OIDC federation. Establish the workflow identity and state backend before the main environment run.
- The provisioning workflow bootstraps Argo CD. The same app chart and telemetry configuration used on kind deploy from Git. A gRPC ping succeeds on EKS.

### 2. Verify routing and access

- The ping service and a PR preview have authenticated gRPC routes over TLS defined in Git using Gateway API and a compatible controller. Check that approved users can reach them, unauthorized clients are denied, and the preview route is removed on PR close.
- Workloads that need AWS access use EKS Pod Identity and only their required permissions. Secret values live in AWS Secrets Manager.
- An enforced NetworkPolicy permits traffic between ping peers and blocks an unrelated preview namespace.

### 3. Exercise scaling and an upgrade

- Use k6 to compare gRPC throughput and latency at two fixed replica counts. Use a metric Kubernetes can read to drive HPA. HPA owns the replica count while GitOps manages the other workload settings.
- Under constrained capacity, show the difference between desired and ready replicas. Use scheduling events to identify the capacity limit. Repeat with Karpenter and capture when nodes and ready replicas were added and later removed.
- Review EKS upgrade compatibility, rehearse a version change through the workflow during the verification window, and verify that GitOps sync, gRPC over TLS, and telemetry still work.

### 4. Tear down

- After verification, remove the workloads and routes while their controllers can still clean up AWS resources. Use the provisioning workflow to tear down the lab infrastructure. Check for leftover load balancers, compute, and storage. Record any shared resources intentionally retained.
