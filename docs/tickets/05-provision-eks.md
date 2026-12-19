# Ticket 5 · Provision EKS

## 1. Create the cluster

Use GitHub Actions to run Terraform and provision the AWS network, EKS control plane and worker nodes. This ticket covers the cluster and its system components only.

## 2. Limit AWS costs

Automate teardown so the cluster only runs during testing sessions.

## Acceptance criteria

- The EKS API is reachable and worker nodes report `Ready`.
- System Pods for CoreDNS, kube-proxy and the AWS VPC CNI are running and ready.
- Teardown removes the cluster and its billable dependencies.
- The same Git revision can recreate the environment without manual repairs.
