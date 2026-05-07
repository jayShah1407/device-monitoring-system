# Device Monitoring System

A full-stack demo that monitors a simulated IoT device. A Node.js backend subscribes to MQTT messages from a simulator, exposes them over a REST API, and a Flutter client renders the live state with alerts, logs, and ON/OFF controls.

```
┌────────────┐  MQTT publish   ┌────────────┐   REST    ┌────────────┐
│ simulator  │ ───────────────▶│  backend   │ ─────────▶│  frontend  │
│  (Node)    │◀─── command ────│  (Node)    │◀───────── │  (Flutter) │
└────────────┘                 └────────────┘           └────────────┘
        ▲                            ▲
        └──── HiveMQ public broker ──┘
              (mqtt://broker.hivemq.com:1883)
```

> **Recommended:** Run the frontend on **Flutter Web** (Chrome). The layout is tuned for a desktop browser and the experience is noticeably smoother there than on a mobile emulator.

## Repository layout

```
device-monitoring-system/
├── backend/      # Node.js API + MQTT subscriber + device simulator
└── frontend/     # Flutter client (web / Android / iOS / desktop)
```

## Prerequisites

- **Node.js** 18+ and npm — for the backend and simulator.
- **Flutter SDK** `>=3.9.2` (Dart `^3.9.2`) — verify with `flutter --version`.
- **Chrome** — for the recommended web build of the frontend.
- Internet access — the backend connects to the public HiveMQ broker by default; no local broker required.

## 1. Start the backend

The backend has two processes you need to run: the **API server** (which subscribes to MQTT and serves REST endpoints) and the **device simulator** (which publishes fake temperature readings every 15 seconds).

### Install dependencies

```bash
cd backend
npm install
```

### Run the API server

```bash
# Terminal 1 — from the backend/ folder
npm start
```

This starts the server on `http://localhost:3000`, connects to the MQTT broker, and subscribes to `devicemonitor/<DEVICE_ID>/data`.

For auto-reload during development:

```bash
npm run dev
```

### Run the device simulator

```bash
# Terminal 2 — from the backend/ folder
node simulator.js
```

The simulator publishes a reading every 15s and listens for `toggle` / `set` commands from the backend.

### Verify the backend is up

```bash
curl http://localhost:3000/health
# { "ok": true, "mqttConnected": true }

curl http://localhost:3000/api/status
```

### Available endpoints

| Method | Path           | Description                                       |
| ------ | -------------- | ------------------------------------------------- |
| GET    | `/health`      | Liveness + MQTT connection status                 |
| GET    | `/api/status`  | Latest reading, online state, alert flag          |
| GET    | `/api/logs`    | Last 20 readings (newest first)                   |
| POST   | `/api/toggle`  | Toggle the device ON ↔ OFF                        |
| POST   | `/api/command` | Set device state explicitly — body `{ "status": "ON" \| "OFF" }` |

### Configuration (env vars)

All optional — sensible defaults are set in [backend/server.js](backend/server.js).

| Variable          | Default                          | Purpose                                            |
| ----------------- | -------------------------------- | -------------------------------------------------- |
| `PORT`            | `3000`                           | HTTP port for the API                              |
| `MQTT_BROKER_URL` | `mqtt://broker.hivemq.com:1883`  | MQTT broker for both server and simulator          |
| `DEVICE_ID`       | `device-001`                     | Used to build the MQTT topic names                 |
| `TEMP_THRESHOLD`  | `32`                             | °C above which a reading is flagged as an alert    |

## 2. Start the frontend

```bash
cd frontend
flutter pub get
```

### Flutter Web (recommended)

```bash
flutter run -d chrome
```

Talks to the backend at `http://localhost:3000` — no extra config required.

### Android emulator

```bash
flutter run -d emulator-5554   # or just: flutter run
```

The app automatically maps `localhost` to `10.0.2.2` for the Android emulator (see [frontend/lib/config.dart](frontend/lib/config.dart)).

### iOS simulator / desktop

```bash
flutter run -d ios       # iOS simulator
flutter run -d macos     # macOS desktop
```

## Configuring the backend URL in the app

The base URL is resolved per-platform in [frontend/lib/config.dart](frontend/lib/config.dart):

- Web / iOS / desktop → `http://localhost:3000`
- Android emulator → `http://10.0.2.2:3000`

Update that file if your backend runs on a different host or port (e.g. your machine's LAN IP for a physical Android device).

## Troubleshooting

- **"MQTT not connected" when toggling** — the backend lost its broker connection. Restart `npm start`.
- **No readings showing** — make sure `simulator.js` is running; readings publish every 15 seconds.
- **Frontend can't reach the backend on Android** — confirm you're on the emulator (uses `10.0.2.2`), not a physical device. For a physical device, set the URL to your machine's LAN IP in [frontend/lib/config.dart](frontend/lib/config.dart).
- **Port 3000 already in use** — run with a different port: `PORT=4000 npm start`, then update the URL in [frontend/lib/config.dart](frontend/lib/config.dart).
