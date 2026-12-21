# Local development

Run commands from the repository root.

## Run the ping service locally

Requires Python 3.10 or later.

```sh
python -m pip install -r src/ping/requirements.txt
```

Run each server in a separate terminal.

```sh
PYTHONPATH=src PING_NODE_NAME=alpha PING_LISTEN='[::1]:50051' PING_PEERS='[::1]:50052' PING_MAX_HOPS=2 python -m ping.server
```

```sh
PYTHONPATH=src PING_NODE_NAME=beta PING_LISTEN='[::1]:50052' PING_PEERS='[::1]:50051' PING_MAX_HOPS=2 python -m ping.server
```

Ping from a third terminal.

```sh
PYTHONPATH=src python -m ping.client '[::1]:50051'
```

Expect `alpha` → `beta`. [Ping configuration](../src/ping/README.md)

## Deploy the ping service on kind

Requires Docker, kind, kubectl and Helm.

Start Docker. Create the cluster once.

```sh
kind create cluster
```

Build and deploy.

```sh
kubectl config use-context kind-kind
docker build -t ping-as-a-service:local src/ping
kind load docker-image ping-as-a-service:local
helm template ping ./k8s/ping -n local | kubectl apply -n local -f -
kubectl rollout status deployment/ping-deployment -n local
```

After code changes, rebuild and restart.

```sh
docker build -t ping-as-a-service:local src/ping
kind load docker-image ping-as-a-service:local
kubectl rollout restart deployment/ping-deployment -n local
kubectl rollout status deployment/ping-deployment -n local
```

## Test on kind

```sh
kubectl exec -n local deployment/ping-deployment -- python -m ping.client ping-service:50051
```

Expect a request ID and 2–4 hops. Consecutive Pods should differ.

## Deploy monitoring on kind

```sh
helm repo add grafana-community https://grafana-community.github.io/helm-charts
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts

helm upgrade --install loki grafana-community/loki --version 22.1.0 -n observability --create-namespace -f k8s/observability/loki.yaml --wait
helm upgrade --install prometheus prometheus-community/prometheus --version 31.2.0 -n observability -f k8s/observability/prometheus.yaml --wait
helm upgrade --install tempo grafana-community/tempo --version 3.2.2 -n observability -f k8s/observability/tempo.yaml --wait
helm upgrade --install otel open-telemetry/opentelemetry-collector --version 0.185.0 -n observability -f k8s/observability/opentelemetry.yaml --wait
helm upgrade --install grafana grafana-community/grafana --version 15.0.0 -n observability \
  -f k8s/observability/grafana.yaml \
  --set-file dashboards.default.ping.json=k8s/observability/dashboards/ping.json --wait
```

## Open Grafana

Copy the printed password. Leave the port forward running.

```sh
kubectl get secret grafana -n observability -o jsonpath='{.data.admin-password}' | base64 -d
echo
kubectl port-forward -n observability svc/grafana 3000:80
```

Sign in to [Grafana](http://localhost:3000/d/ping-overview/ping-as-a-service) as `admin`.

## Delete the local cluster

This deletes all workloads and stored data in the default kind cluster.

```sh
kind delete cluster --name kind
```
