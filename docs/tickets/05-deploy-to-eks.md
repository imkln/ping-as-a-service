# Ticket 5 · Deploy to EKS

> A merge to main should put a tested build on EKS without anyone deploying from a laptop.

## 1. Provision a temporary environment

Define the network, EKS cluster, worker capacity, add-ons and ECR repository in Terraform. Establish remote state and AWS access through GitHub OIDC. Run reviewed infrastructure changes through GitHub Actions. Prepare teardown before creating billable resources.

## 2. Deliver a build from GitHub

Have GitHub Actions test the change, publish the image to ECR and update the desired image digest in Git. Bootstrap Argo CD to sync the Helm chart and telemetry configuration. Leave replica counts under autoscaler control.

## 3. Provide secure access

Expose authenticated gRPC over TLS using Gateway API and a compatible controller. Use EKS Pod Identity for workloads that need AWS access and Secrets Manager for secret values.

## 4. Tear down the environment

Remove routes and workloads while their controllers can clean up AWS resources. Destroy the temporary infrastructure through the workflow and account for any retained resources.

## Acceptance criteria

- A merge to main results in a successful multi-hop ping on EKS. The running image digest maps to the tested commit, and the request appears in Grafana.
- An authorized client can ping over TLS. An unauthorized client is denied.
- Argo CD corrects drift, prunes removed resources and restores the previous working build after a Git revert.
- Teardown leaves no unexpected compute, load balancers or storage. The workflow can recreate the environment.
