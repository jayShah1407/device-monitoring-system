const express = require('express');
const cors = require('cors');
const mqtt = require('mqtt');

const PORT = process.env.PORT || 3000;
const BROKER_URL = process.env.MQTT_BROKER_URL || 'mqtt://broker.hivemq.com:1883';
const DEVICE_ID = process.env.DEVICE_ID || 'device-001';
const TEMP_THRESHOLD = Number(process.env.TEMP_THRESHOLD || 32);
const OFFLINE_AFTER_MS = 20_000; // device considered offline if no data for 20s (sim publishes every 15s)

const DATA_TOPIC = `devicemonitor/${DEVICE_ID}/data`;
const COMMAND_TOPIC = `devicemonitor/${DEVICE_ID}/command`;

// In-memory store
const state = {
  deviceId: DEVICE_ID,
  temperature: null,
  status: 'OFF',
  lastSeen: null,
};
const logs = []; // newest first, capped at 20

function pushLog(entry) {
  logs.unshift(entry);
  if (logs.length > 20) logs.length = 20;
}

function isOnline() {
  if (!state.lastSeen) return false;
  return Date.now() - new Date(state.lastSeen).getTime() < OFFLINE_AFTER_MS;
}

// ── MQTT ──────────────────────────────────────────────────────────────────────
const client = mqtt.connect(BROKER_URL, {
  clientId: `backend_${process.pid}_${Date.now()}`,
  clean: true,
  reconnectPeriod: 3000,
});

client.on('connect', () => {
  console.log(`MQTT connected → ${BROKER_URL}`);
  client.subscribe(DATA_TOPIC, { qos: 0 }, (err) => {
    if (err) console.error('Subscribe error:', err);
    else console.log(`Subscribed to ${DATA_TOPIC}`);
  });
});

client.on('message', (topic, message) => {
  if (topic !== DATA_TOPIC) return;
  try {
    const payload = JSON.parse(message.toString());
    state.temperature = payload.temperature;
    state.status = payload.status;
    state.lastSeen = payload.timestamp || new Date().toISOString();

    const alert = typeof payload.temperature === 'number' && payload.temperature > TEMP_THRESHOLD;
    pushLog({
      temperature: payload.temperature,
      status: payload.status,
      timestamp: state.lastSeen,
      alert,
    });
    console.log(`← ${DATA_TOPIC}`, payload, alert ? '⚠️ ALERT' : '');
  } catch (e) {
    console.error('Bad data payload:', e.message);
  }
});

client.on('error', (err) => console.error('MQTT error:', err.message));

function sendCommand(cmd) {
  if (!client.connected) return false;
  client.publish(COMMAND_TOPIC, JSON.stringify(cmd), { qos: 1 });
  console.log(`→ ${COMMAND_TOPIC}`, cmd);
  return true;
}

// ── HTTP API ──────────────────────────────────────────────────────────────────
const app = express();
app.use(cors());
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ ok: true, mqttConnected: client.connected });
});

app.get('/api/status', (_req, res) => {
  res.json({
    ...state,
    online: isOnline(),
    threshold: TEMP_THRESHOLD,
    alert: typeof state.temperature === 'number' && state.temperature > TEMP_THRESHOLD,
  });
});

app.get('/api/logs', (_req, res) => {
  res.json({ logs });
});

app.post('/api/toggle', (_req, res) => {
  const ok = sendCommand({ action: 'toggle' });
  if (!ok) return res.status(503).json({ success: false, message: 'MQTT not connected' });
  res.json({ success: true, message: 'Toggle command sent' });
});

app.post('/api/command', (req, res) => {
  const { status } = req.body || {};
  if (status !== 'ON' && status !== 'OFF') {
    return res.status(400).json({ success: false, message: 'status must be ON or OFF' });
  }
  const ok = sendCommand({ action: 'set', status });
  if (!ok) return res.status(503).json({ success: false, message: 'MQTT not connected' });
  res.json({ success: true, message: `Sent set ${status}` });
});

app.use((_req, res) => res.status(404).json({ success: false, message: 'Not found' }));

app.listen(PORT, () => {
  console.log(`Backend running on http://localhost:${PORT}`);
  console.log(`Device: ${DEVICE_ID} | Threshold: ${TEMP_THRESHOLD}°C`);
});
