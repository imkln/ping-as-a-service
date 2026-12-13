import argparse
import json
from uuid import uuid4

import grpc

from . import ping_pb2, ping_pb2_grpc


def main():
    parser = argparse.ArgumentParser(description="Send a gRPC ping and print its ordered route.")
    parser.add_argument("target", help="gRPC address in host:port form")
    args = parser.parse_args()
    request_id = uuid4().hex
    with grpc.insecure_channel(args.target) as channel:
        try:
            reply = ping_pb2_grpc.PingServiceStub(channel).Ping(
                ping_pb2.PingRequest(request_id=request_id), timeout=5
            )
        except grpc.RpcError as error:
            raise SystemExit(f"{request_id}: {error.code().name}: {error.details()}") from error
    print(json.dumps({
        "request_id": reply.request_id,
        "hops": [{"node": hop.node, "version": hop.version} for hop in reply.hops],
    }, indent=2))


if __name__ == "__main__":
    main()
