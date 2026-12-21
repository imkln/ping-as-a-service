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

## Open Grafana

Copy the printed password. Leave the port forward running.

```sh
kubectl get secret grafana -n observability -o jsonpath='{.data.admin-password}' | base64 -d
echo
kubectl port-forward -n observability svc/grafana 3000:80
```

Sign in to [Grafana](http://localhost:3000/d/ping-overview/ping-as-a-service) as `admin`.
