# Local development

Run the examples from the repository root with Python 3.14.

## Run the ping service

Install the ping dependencies with `python -m pip install -r src/ping/requirements.txt`. To see one instance forward a ping to another, start one server in each of two terminals:

```sh
PYTHONPATH=src PING_NODE_NAME=alpha PING_LISTEN='[::1]:50051' PING_PEERS='[::1]:50052' PING_MAX_HOPS=2 python -m ping.server
```

```sh
PYTHONPATH=src PING_NODE_NAME=beta PING_LISTEN='[::1]:50052' PING_PEERS='[::1]:50051' PING_MAX_HOPS=2 python -m ping.server
```

In a third terminal, send a ping to either instance:

```sh
PYTHONPATH=src python -m ping.client '[::1]:50051'
```

The reply should list `alpha` and then `beta`. With no peers configured, the server defaults to a single-visit reply.

## Test on kind

Use the Service name and its `port` when sending a ping from inside the cluster. The Service forwards to the container’s `targetPort`. For the default server settings, use TCP port `50051` for both.

If the Service has no endpoints, compare its `spec.selector` with the Pods’ labels and check their readiness. Changing the Service’s `metadata.name` creates a second Service when you apply the manifest. The original Service stays in the cluster.

### Ping configuration

| Variable | Effect |
| --- | --- |
| `PING_LISTEN` | Bind address. Defaults to `0.0.0.0:50051` so other containers can reach the server. The examples above use `[::1]` to keep traffic local. |
| `PING_PEERS` | Comma-separated gRPC addresses of peers that an instance may forward to. |
| `PING_PEER_DNS` | Headless Service name for peer discovery on port 50051. Use instead of `PING_PEERS`. Each relay chooses a random address other than its own. |
| `POD_IP` | The Pod’s own IP, supplied by Kubernetes for DNS peer discovery. |
| `PING_MIN_HOPS`, `PING_MAX_HOPS` | Total instance visits including the entry instance. Defaults to 2–4 with peers, or 1–1 without. Maximum supported budget is 16. |
| `PING_HOP_CHANCE` | Chance of adding each visit beyond the minimum, up to the maximum. Defaults to 0.5. |
| `PING_NODE_NAME`, `PING_VERSION` | Labels returned for each visit. Default to the hostname and `dev`. |
| `PING_TIMEOUT_SECONDS` | Maximum time an outbound relay call can wait. Defaults to 2 seconds. |

The entry instance chooses the hop budget. Each relay consumes one visit, so peers can point back at one another without creating an endless request. The server also implements the standard gRPC health service. It is meant for a local or private lab network.

Set the minimum and maximum to the same value for a repeatable hop count. Use a range and a hop chance when you want mixed request lengths during a lab.

### Update the gRPC contract

[ping.proto](../src/ping/ping.proto) is the source for the checked-in Python stubs. If you change it, regenerate them from the repo root with `grpcio-tools==1.78.0` installed.

```sh
python -m grpc_tools.protoc -Isrc --python_out=src --grpc_python_out=src src/ping/ping.proto
```
