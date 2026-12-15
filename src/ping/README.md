# Ping configuration

| Variable | Effect |
| --- | --- |
| `PING_LISTEN` | Bind address. Defaults to `0.0.0.0:50051` so other containers can reach the server. |
| `PING_PEERS` | Comma-separated gRPC addresses of peers that an instance may forward to. |
| `PING_PEER_DNS` | Headless Service name for peer discovery on port 50051. Use instead of `PING_PEERS`. Each relay chooses a random address other than its own. |
| `POD_IP` | The Pod’s own IP, supplied by Kubernetes for DNS peer discovery. |
| `PING_MIN_HOPS`, `PING_MAX_HOPS` | Total instance visits including the entry instance. Defaults to 2–4 with peers, or 1–1 without. |
| `PING_HOP_CHANCE` | Chance of adding each visit beyond the minimum, up to the maximum. Defaults to 0.5. |
| `PING_FAILURE_RATE` | Probability of returning `UNAVAILABLE` on each visit, including the first. Defaults to 0 (disabled). Set `ping.failureRate` in Helm to a number from 0 to 1. |
| `PING_NODE_NAME`, `PING_VERSION` | Labels returned for each visit. Default to the hostname and `dev`. |
| `PING_TIMEOUT_SECONDS` | Maximum time an outbound relay call can wait. Defaults to 2 seconds. |

## Update the gRPC contract

[ping.proto](ping.proto) is the source for the checked-in Python stubs. If you change it, regenerate them from the repo root with `grpcio-tools==1.78.0` installed.

```sh
python -m grpc_tools.protoc -Isrc --python_out=src --grpc_python_out=src src/ping/ping.proto
```
