import os
from contextlib import contextmanager
from time import perf_counter

from opentelemetry import propagate, trace
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
from prometheus_client import Counter, Histogram, start_http_server

REQUESTS = Counter("ping_requests", "Client pings, excluding relays", ["outcome"])
LATENCY = Histogram("ping_request_duration_seconds", "End-to-end ping latency")
TRACER = trace.get_tracer("ping")


def configure(name, version):
    if port := os.getenv("PING_METRICS_PORT"):
        REQUESTS.labels("success")
        REQUESTS.labels("error")
        start_http_server(int(port))
    if os.getenv("OTEL_EXPORTER_OTLP_TRACES_ENDPOINT"):
        resource = Resource.create({
            "service.name": "ping",
            "service.version": version,
            "service.instance.id": name,
        })
        provider = TracerProvider(resource=resource)
        provider.add_span_processor(BatchSpanProcessor(OTLPSpanExporter()))
        trace.set_tracer_provider(provider)


@contextmanager
def record_call(method, request_id, node, context):
    parent = propagate.extract(dict(context.invocation_metadata()))
    attributes = {"ping.request_id": request_id, "k8s.pod.name": node}
    with TRACER.start_as_current_span(
        method, context=parent, kind=trace.SpanKind.SERVER, attributes=attributes
    ):
        start = perf_counter()
        outcome = "error"
        try:
            yield
            outcome = "success"
        finally:
            if method == "Ping":
                REQUESTS.labels(outcome).inc()
                LATENCY.observe(perf_counter() - start)


def relay_metadata():
    headers = {}
    propagate.inject(headers)
    return tuple(headers.items())


def trace_id():
    context = trace.get_current_span().get_span_context()
    return trace.format_trace_id(context.trace_id) if context.is_valid else "-"
