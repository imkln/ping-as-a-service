#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/../.."

namespace=${1:?Usage: run.sh <namespace> [capacity|burst|sustained]}
scenario=${2:-capacity}

kubectl --context kind-kind -n "$namespace" run ping-load \
  --image=grafana/k6:1.3.0 --restart=Never --rm -i \
  --env="SCENARIO=$scenario" --env="PING_PROTO=$(cat src/ping/ping.proto)" \
  --command -- sh -c '
    printf "%s\n" "$PING_PROTO" > /tmp/ping.proto
    exec k6 run -
  ' < tests/load/ping.js
