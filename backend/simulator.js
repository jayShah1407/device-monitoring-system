const mqtt = require('mqtt');

const BROKER_URL = process.env.MQTT_BROKER_URL || 'mqtt://broker.hivemq.com:1883';
const DEVICE_ID = process.env.DEVICE_ID || 'device-001';

const DATA_TOPIC = `devicemonitor/${DEVICE_ID}/data`;
const COMMAND_TOPIC = `devicemonitor/${DEVICE_ID}/command`;

let status = 'ON';

const client = mqtt.connect(BROKER_URL, {
  clientId: `simulator_${DEVICE_ID}_${Date.now()}`,
  clean: true,
  reconnectPeriod: 3000,
});

client.on('connect', () => {
  console.log(`[${DEVICE_ID}] Connected to ${BROKER_URL}`);
  client.subscribe(COMMAND_TOPIC, { qos: 1 }, (err) => {
    if (err) console.error('Subscribe error:', err);
    else console.log(`[${DEVICE_ID}] Subscribed to ${COMMAND_TOPIC}`);
  });
});

client.on('message', (topic, message) => {
  if (topic !== COMMAND_TOPIC) return;
  try {
    const cmd = JSON.parse(message.toString());
    if (cmd.action === 'toggle') {
      status = status === 'ON' ? 'OFF' : 'ON';
    } else if (cmd.action === 'set' && (cmd.status === 'ON' || cmd.status === 'OFF')) {
      status = cmd.status;
    }
    console.log(`[${DEVICE_ID}] Command received → status is now ${status}`);
    publishReading();
  } catch (e) {
    console.error('Bad command payload:', e.message);
  }
});

client.on('error', (err) => console.error('MQTT error:', err.message));

function randomTemperature() {
  // 22-35°C with one decimal
  return Math.round((22 + Math.random() * 13) * 10) / 10;
}

function publishReading() {
  const payload = {
    deviceId: DEVICE_ID,
    temperature: status === 'ON' ? randomTemperature() : 0,
    status,
    timestamp: new Date().toISOString(),
  };
  client.publish(DATA_TOPIC, JSON.stringify(payload), { qos: 0 });
  console.log(`[${DEVICE_ID}] → ${DATA_TOPIC}`, payload);
}

const PUBLISH_INTERVAL_MS = 15_000;

setInterval(() => {
  if (client.connected) publishReading();
}, PUBLISH_INTERVAL_MS);

process.on('SIGINT', () => {
  console.log(`\n[${DEVICE_ID}] Shutting down`);
  client.end(true, () => process.exit(0));
});
