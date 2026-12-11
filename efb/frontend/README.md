# Zombie Studios EFB - Frontend

## WebSocket Client (separate folder)
- Location: `frontend/src/ws-client/` — clearly separated from `pages/`, `components/`, `assets/`
- No Zustand — uses React Context API + built-in hooks only
- Connects to `ws://127.0.0.1:8087` (C++ WebSocket server inside the X-Plane plugin)
- Auto-connects on mount, auto-reconnects with exponential backoff on disconnect
- Runs embedded inside the plugin's browser window — no separate browser needed

### Files
```
ws-client/
├── types.ts        # TypeScript interfaces for the JSON protocol
├── client.ts       # Raw WebSocket connection manager (no React)
├── context.tsx     # React Context provider + hooks
└── index.ts        # Public exports
```

### Hooks
- `useWebSocket()` — connection state (`connected`, `connecting`, `error`, `url`) + actions (`send`, `subscribe`, `unsubscribe`, `set`, `getDataref`)
- `useDataref(dataref, { rate_hz })` — reactive subscription to a single dataref; returns `{ value, timestamp_ms, subscribed, connected, error }`
- `<WsProvider>` — wraps the app; manages one shared WebSocketClient instance

### Usage example
```tsx
import { useDataref } from './ws-client'

function AltitudeDisplay() {
  const { value, connected, error } = useDataref('sim/cockpit2/gauges/indicators/altitude_ft_pilot', { rate_hz: 4 })
  return <div>{connected ? value : error}</div>
}
```

## Build
- Dev: `pnpm run dev` (Vite on `localhost:5173`)
- Production: `pnpm run build` → outputs to `dist/` (copied into plugin bundle's `Resources/www/` by deploy script)

## Connection
- URL: `ws://127.0.0.1:8087`
- JSON message schema: see `../docs/WEBSOCKET_PROTOCOL.md`

## Getting Started (Frontend) - FOR DEVS ONLY
```bash
cd frontend
pnpm install
pnpm run dev
```

## Contributors (Discord)
* **FirstLastName99**
* **lkoledic**
