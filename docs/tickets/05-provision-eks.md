# Ticket 5 · Provision EKS

## 1. Create the cluster

Use Terraform and GitHub Actions to provision the network, EKS cluster and workers from Git.

## 2. Limit AWS costs

Automate teardown so the cluster only runs during testing sessions.

## Acceptance criteria

- A fresh deployment produces a reachable cluster with Ready workers that can run Pods.
- Teardown removes the cluster and its billable dependencies.
- The same Git revision can recreate the environment without manual repairs.
