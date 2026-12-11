# WebSocket Protocol

## Connection
- URL: `ws://127.0.0.1:8087`
- Default port: `8087` — must match the WebSocket server port
- Frontend runs in the embedded browser / dev server

## Message format
- All messages: JSON, one per WebSocket frame

## Client → Server
- Subscribe to a dataref:
  `{ "type": "subscribe", "dataref": "sim/cockpit/...", "rate_hz": 4 }`
- Unsubscribe from a dataref:
  `{ "type": "unsubscribe", "dataref": "sim/cockpit/..." }`
- Set a dataref value:
  `{ "type": "set", "dataref": "sim/cockpit/...", "value": 1.0 }`

## Server → Client
- Dataref update:
  `{ "type": "dataref", "dataref": "sim/cockpit/...", "value": 1.0, "timestamp_ms": 123 }`
- Error:
  `{ "type": "error", "message": "unknown dataref" }`

## Default port
- `8087` — must match the WebSocket server port
