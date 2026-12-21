from __future__ import annotations

import asyncio
import logging
import math
import os
import random
import re
import signal
import socket
from dataclasses import dataclass
from uuid import uuid4

import grpc
from grpc_health.v1 import health, health_pb2, health_pb2_grpc

from . import ping_pb2, ping_pb2_grpc, telemetry

SERVICE_NAME = ping_pb2.DESCRIPTOR.services_by_name["PingService"].full_name
REQUEST_ID = re.compile(r"[A-Za-z0-9_.-]{1,64}")
LOG = logging.getLogger(__name__)


@dataclass(frozen=True)
class Settings:
    listen: str
    name: str
    version: str
    peers: tuple[str, ...]
    min_hops: int
    max_hops: int
    hop_chance: float
    timeout: float
    peer_dns: str = ""
    pod_ip: str = ""
    failure_rate: float = 0.0

    @classmethod
    def from_env(cls) -> Settings:
        peers = tuple(dict.fromkeys(
            peer.strip() for peer in os.getenv("PING_PEERS", "").split(",") if peer.strip()
        ))
        peer_dns = os.getenv("PING_PEER_DNS", "")
        pod_ip = os.getenv("POD_IP", "")
        if peer_dns and (peers or not pod_ip):
            raise ValueError("PING_PEER_DNS requires POD_IP and cannot be combined with PING_PEERS")
        min_hops = int(os.getenv("PING_MIN_HOPS", "2" if peers or peer_dns else "1"))
        max_hops = int(os.getenv("PING_MAX_HOPS", "4" if peers or peer_dns else "1"))
        hop_chance = float(os.getenv("PING_HOP_CHANCE", "0.5"))
        failure_rate = float(os.getenv("PING_FAILURE_RATE", "0"))
        timeout = float(os.getenv("PING_TIMEOUT_SECONDS", "2"))
        if not 1 <= min_hops <= max_hops:
            raise ValueError("Hop counts must satisfy 1 <= min <= max")
        if not 0 <= hop_chance <= 1:
            raise ValueError("PING_HOP_CHANCE must be between 0 and 1")
        if not 0 <= failure_rate <= 1:
            raise ValueError("PING_FAILURE_RATE must be between 0 and 1")
        if not math.isfinite(timeout) or timeout <= 0:
            raise ValueError("PING_TIMEOUT_SECONDS must be finite and positive")
        return cls(
            listen=os.getenv("PING_LISTEN", "0.0.0.0:50051"),
            name=os.getenv("PING_NODE_NAME", socket.gethostname()),
            version=os.getenv("PING_VERSION", "local"),
            peers=peers,
            peer_dns=peer_dns,
            pod_ip=pod_ip,
            min_hops=min_hops,
            max_hops=max_hops,
            hop_chance=hop_chance,
            failure_rate=failure_rate,
            timeout=timeout,
        )


async def discover_peer(host: str, pod_ip: str) -> str | None:
    family = socket.AF_INET6 if ":" in pod_ip else socket.AF_INET
    records = await asyncio.get_running_loop().getaddrinfo(
        host, 50051, family=family, type=socket.SOCK_STREAM
    )
    peers = {record[4][0] for record in records} - {pod_ip}
    if not peers:
        return None
    ip = random.choice(tuple(peers))
    return f"[{ip}]:50051" if family == socket.AF_INET6 else f"{ip}:50051"


class PingService(ping_pb2_grpc.PingServiceServicer):
    def __init__(self, settings: Settings):
        self.settings = settings
        self.channels = [grpc.aio.insecure_channel(peer) for peer in settings.peers]
        self.peers = [
            (target, ping_pb2_grpc.PingServiceStub(channel))
            for target, channel in zip(settings.peers, self.channels)
        ]

    async def close(self):
        await asyncio.gather(*(channel.close() for channel in self.channels))

    async def Ping(self, request, context):
        request_id = request.request_id or uuid4().hex
        hops = self.settings.min_hops
        while hops < self.settings.max_hops and random.random() < self.settings.hop_chance:
            hops += 1
        with telemetry.record_call("Ping", request_id, self.settings.name, context):
            return await self.visit(request_id, hops - 1, context)

    async def Relay(self, request, context):
        with telemetry.record_call("Relay", request.request_id, self.settings.name, context):
            return await self.visit(request.request_id, request.remaining_hops, context)

    def log_hop(self, request_id, remaining_hops, peer, status, event):
        LOG.log(
            logging.INFO if status == grpc.StatusCode.OK else logging.WARNING,
            "request_id=%s node=%s version=%s remaining_hops=%s peer=%s status=%s event=%s trace_id=%s",
            request_id, self.settings.name, self.settings.version, remaining_hops, peer, status.name, event,
            telemetry.trace_id(),
        )

    async def visit(self, request_id, remaining_hops, context):
        if not REQUEST_ID.fullmatch(request_id) or remaining_hops >= self.settings.max_hops:
            await context.abort(grpc.StatusCode.INVALID_ARGUMENT, "Invalid request ID or hop count")

        if self.settings.failure_rate and random.random() < self.settings.failure_rate:
            self.log_hop(request_id, remaining_hops, "-", grpc.StatusCode.UNAVAILABLE, "injected_failure")
            await context.abort(grpc.StatusCode.UNAVAILABLE, "Simulated ping failure")

        reply = ping_pb2.PingReply(request_id=request_id)
        reply.hops.add(node=self.settings.name, version=self.settings.version)
        if remaining_hops == 0:
            self.log_hop(request_id, remaining_hops, "-", grpc.StatusCode.OK, "complete")
            return reply

        if self.settings.peer_dns:
            try:
                target = await discover_peer(self.settings.peer_dns, self.settings.pod_ip)
            except socket.gaierror:
                self.log_hop(request_id, remaining_hops, self.settings.peer_dns, grpc.StatusCode.UNAVAILABLE, "dns_error")
                await context.abort(grpc.StatusCode.UNAVAILABLE, "Peer DNS lookup failed")
            if not target:
                self.log_hop(request_id, remaining_hops, self.settings.peer_dns, grpc.StatusCode.UNAVAILABLE, "no_ready_peer")
                await context.abort(grpc.StatusCode.UNAVAILABLE, "No other ready ping Pod")
            async with grpc.aio.insecure_channel(target) as channel:
                peer = ping_pb2_grpc.PingServiceStub(channel)
                return await self.forward(reply, remaining_hops, context, target, peer)

        if not self.peers:
            self.log_hop(request_id, remaining_hops, "-", grpc.StatusCode.FAILED_PRECONDITION, "no_peer")
            await context.abort(grpc.StatusCode.FAILED_PRECONDITION, "A relay hop needs a configured peer")
        return await self.forward(reply, remaining_hops, context, *random.choice(self.peers))

    async def forward(self, reply, remaining_hops, context, target, peer):
        request_id = reply.request_id
        remaining_time = context.time_remaining()
        timeout = self.settings.timeout if remaining_time is None else min(self.settings.timeout, remaining_time)
        if timeout <= 0:
            self.log_hop(request_id, remaining_hops, target, grpc.StatusCode.DEADLINE_EXCEEDED, "deadline")
            await context.abort(grpc.StatusCode.DEADLINE_EXCEEDED, "Ping deadline expired")

        try:
            downstream = await peer.Relay(
                ping_pb2.RelayRequest(request_id=request_id, remaining_hops=remaining_hops - 1),
                timeout=timeout,
                metadata=telemetry.relay_metadata(),
            )
        except grpc.aio.AioRpcError as error:
            self.log_hop(request_id, remaining_hops, target, error.code(), "relay")
            await context.abort(error.code(), f"Relay failed for request {request_id}")

        self.log_hop(request_id, remaining_hops, target, grpc.StatusCode.OK, "relay")
        reply.hops.extend(downstream.hops)
        return reply


async def serve(settings: Settings):
    server = grpc.aio.server()
    service = PingService(settings)
    ping_pb2_grpc.add_PingServiceServicer_to_server(service, server)
    health_service = health.aio.HealthServicer()
    health_pb2_grpc.add_HealthServicer_to_server(health_service, server)
    stopping = asyncio.Event()
    loop = asyncio.get_running_loop()
    previous_handler = signal.signal(signal.SIGTERM, lambda *_: loop.call_soon_threadsafe(stopping.set))

    try:
        server.add_insecure_port(settings.listen)
        await health_service.set("", health_pb2.HealthCheckResponse.SERVING)
        await health_service.set(SERVICE_NAME, health_pb2.HealthCheckResponse.SERVING)
        await server.start()
        LOG.info("node=%s listening=%s", settings.name, settings.listen)
        await stopping.wait()
    finally:
        signal.signal(signal.SIGTERM, previous_handler)
        await server.stop(grace=2)
        await service.close()


def main():
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    try:
        settings = Settings.from_env()
    except ValueError as error:
        raise SystemExit(f"Invalid ping configuration: {error}") from error
    try:
        telemetry.configure(settings.name, settings.version)
        asyncio.run(serve(settings))
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
