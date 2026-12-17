import { check } from 'k6';
import grpc from 'k6/net/grpc';

const client = new grpc.Client();
client.load(['/tmp'], 'ping.proto');

const profiles = {
  capacity: {
    startRate: 50,
    stages: [50, 100, 200, 300, 500].flatMap(target => [
      { target, duration: '1s' },
      { target, duration: '1m' },
    ]),
  },
  burst: {
    startRate: 10,
    stages: [
      { target: 10, duration: '1m' },
      { target: 500, duration: '1s' },
      { target: 500, duration: '30s' },
      { target: 10, duration: '1s' },
      { target: 10, duration: '2m' },
    ],
  },
  sustained: {
    startRate: 250,
    stages: [{ target: 250, duration: '4m' }],
  },
};

const scenario = __ENV.SCENARIO;
if (!Object.keys(profiles).includes(scenario)) {
  throw new Error('Choose capacity, burst or sustained');
}

export const options = {
  scenarios: {
    [scenario]: {
      executor: 'ramping-arrival-rate',
      timeUnit: '1s',
      gracefulStop: '5s',
      preAllocatedVUs: 20,
      maxVUs: 100,
      ...profiles[scenario],
    },
  },
};

let connected = false;

export default function () {
  if (!connected) {
    client.connect('ping-service:50051', { plaintext: true, timeout: '5s' });
    connected = true;
  }

  const response = client.invoke('ping.v1.PingService/Ping', {}, { timeout: '5s' });
  check(response, {
    'multi-hop ping succeeded': r => r.status === grpc.StatusOK && r.message?.hops?.length >= 2,
  });
}
