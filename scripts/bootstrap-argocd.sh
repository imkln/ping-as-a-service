#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../k8s/argocd"

cluster=$TF_VAR_app_name

set_access() {
  local id status
  id=$(aws eks update-cluster-config --name "$cluster" \
    --resources-vpc-config "{\"publicAccessCidrs\":$1}" --query update.id --output text)

  for ((i = 0; i < 60; i++)); do
    status=$(aws eks describe-update --name "$cluster" --update-id "$id" --query update.status --output text)
    case "$status" in
      Successful) return 0 ;;
      InProgress) sleep 10 ;;
      *) echo "EKS update $id ended with $status" >&2; return 1 ;;
    esac
  done
  echo "Timed out waiting for EKS update $id" >&2
  return 1
}

runner_ip=$(curl -4fsS https://checkip.amazonaws.com)
cidrs=$(jq -c --arg ip "$runner_ip/32" '. + [$ip]' <<< "$TF_VAR_api_access_cidrs")
trap 'set_access "$TF_VAR_api_access_cidrs"' EXIT
set_access "$cidrs"

aws eks update-kubeconfig --name "$cluster"
helm upgrade --install argocd argo-cd --repo https://argoproj.github.io/argo-helm \
  --version 10.20.12 -n argocd --create-namespace -f values.yaml --wait

envsubst '$TF_VAR_app_name $AWS_REGION' < applications/autoscaler.yaml.tmpl > applications/autoscaler.yaml
envsubst '$ECR_REPOSITORY' < applications/ping.yaml.tmpl > applications/ping.yaml
envsubst '$ECR_REPOSITORY' < applications/previews.yaml.tmpl > applications/previews.yaml

kubectl apply -f applications/
