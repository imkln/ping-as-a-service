import asyncio
import os
from dataclasses import replace
from unittest import IsolatedAsyncioTestCase
from unittest.mock import Mock, patch

import grpc
from prometheus_client import REGISTRY

from ping.ping_pb2 import PingRequest, RelayRequest
from ping.server import PingService, Settings, discover_peer


def request_count(outcome):
    return REGISTRY.get_sample_value("ping_requests_total", {"outcome": outcome}) or 0


class PingTests(IsolatedAsyncioTestCase):
    def setUp(self):
        with patch.dict(os.environ, clear=True):
            self.settings = Settings.from_env()
        self.context = Mock(spec=grpc.aio.ServicerContext)
        self.context.invocation_metadata.return_value = ()
        self.context.time_remaining.return_value = None
        self.context.abort.side_effect = self.abort
        self.request = PingRequest(request_id="test-request")

    @staticmethod
    async def abort(code, details):
        raise grpc.aio.AioRpcError(code, (), (), details)

    def pair(self, chance=0, failure_rate=0):
        alpha = PingService(
            replace(self.settings, name="alpha", min_hops=2, max_hops=4, hop_chance=chance)
        )
        beta = PingService(replace(alpha.settings, name="beta", failure_rate=failure_rate))

        def stub(service):
            async def relay(request, **kwargs):
                return await service.Relay(request, self.context)

            return Mock(Relay=relay)

        alpha.peers = [("beta", stub(beta))]
        beta.peers = [("alpha", stub(alpha))]
        return alpha

    async def test_minimum_hops(self):
        reply = await self.pair(chance=0).Ping(self.request, self.context)
        self.assertEqual(reply.request_id, self.request.request_id)
        self.assertEqual([hop.node for hop in reply.hops], ["alpha", "beta"])

    async def test_maximum_hops(self):
        reply = await self.pair(chance=1).Ping(self.request, self.context)
        self.assertEqual(reply.request_id, self.request.request_id)
        self.assertEqual([hop.node for hop in reply.hops], ["alpha", "beta", "alpha", "beta"])

    async def test_forwarded_ping_counts_as_one_success(self):
        before = request_count("success")
        await self.pair().Ping(self.request, self.context)
        self.assertEqual(request_count("success"), before + 1)

    async def test_failed_forwarded_ping_counts_as_one_error(self):
        before = request_count("error")
        with self.assertLogs("ping.server"), self.assertRaises(grpc.aio.AioRpcError):
            await self.pair(failure_rate=1).Ping(self.request, self.context)
        self.assertEqual(request_count("error"), before + 1)

    async def test_peer_failure_reaches_client_and_identifies_failing_pod(self):
        with (
            self.assertLogs("ping.server", level="WARNING") as logs,
            self.assertRaises(grpc.aio.AioRpcError) as error,
        ):
            await self.pair(chance=1, failure_rate=1).Ping(self.request, self.context)
        self.assertEqual(error.exception.code(), grpc.StatusCode.UNAVAILABLE)
        self.assertIn("node=beta", logs.output[0])
        self.assertIn("event=injected_failure", logs.output[0])

    async def test_zero_remaining_hops_stops_forwarding(self):
        reply = await self.pair().Relay(
            RelayRequest(request_id="test", remaining_hops=0), self.context
        )
        self.assertEqual([hop.node for hop in reply.hops], ["alpha"])

    async def test_discovery_excludes_self(self):
        own = (None, None, None, "", ("10.0.0.1", 50051))
        other = (None, None, None, "", ("10.0.0.2", 50051))
        with patch.object(asyncio.get_running_loop(), "getaddrinfo") as lookup:
            lookup.return_value = [own, other]
            self.assertEqual(await discover_peer("ping-peers", "10.0.0.1"), "10.0.0.2:50051")
            lookup.return_value = [own]
            self.assertIsNone(await discover_peer("ping-peers", "10.0.0.1"))
