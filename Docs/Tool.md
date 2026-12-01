# Debian KDE Control API Tools

This document describes the control API exposed by the `debian-kde` container.

## Access

- **Desktop UI**: `http://localhost:3000/` (Selkies/webtop)
- **Control API**: `http://localhost:8080`
- **Auth**: `Authorization: Bearer <KDE_CONTROL_TOKEN>` for all endpoints except `/health`
- **Env vars**: `KDE_CONTROL_TOKEN` or `SANDBAR_TOKEN` enables auth; `CONTROL_PORT` (default `8080`); `DISPLAY` (default `:1`)

## Summary

- **Capabilities reported by `/info`**: 15
- **HTTP endpoints implemented**: 20 (1 health + 7 GET + 12 POST)

## Capabilities (15)

Reported by `GET /info` as `capabilities`:

| Capability | Endpoint(s) | Method | Description |
|---|---|---|---|
| `screenshot` | `/screenshot` | GET | Capture desktop PNG, returned as base64 JSON |
| `click` | `/click` | POST | Move mouse to coordinates and click button |
| `type` | `/type` | POST | Type text via `xdotool type` |
| `key` | `/key` | POST | Send key/chord via `xdotool key` (regex `^[A-Za-z0-9_+]+$`) |
| `scroll` | `/scroll` | POST | Move to coordinates and scroll up/down/left/right |
| `bash` | `/bash` | POST | Run shell command with timeout; returns stdout/stderr/exit_code |
| `mouse` | `/mouse` | GET | Current mouse X/Y |
| `move` | `/move` | POST | Move mouse to coordinates |
| `drag` | `/drag` | POST | Drag from/to coordinates with selected button |
| `windows` | `/windows` | GET | List visible windows (id, name, pid) |
| `active_window` | `/window/active` | GET | Active window id, name, pid, geometry |
| `focus_window` | `/window/focus` | POST | Focus window by `id` or `name` |
| `launch` | `/launch` | POST | Launch command in background via `nohup bash -lc ...` |
| `clipboard` | `/clipboard` | GET/POST | Read or set clipboard text (xclip/xsel) |
| `wait` | `/wait` | POST | Sleep for `seconds` (clamped 0..30) |

## Additional Endpoint

| Endpoint | Method | Auth | Description |
|---|---|---:|---|
| `/health` | GET | No | Liveness check, returns `{"status":"ok"}` |
| `/observe` | GET | Yes | Convenience snapshot: display, resolution, mouse, active window |

## Request/Response Details

### GET `/health`
Response:
```json
{"status":"ok"}
```

### GET `/info`
Response includes `display`, `resolution`, and `capabilities`.

### GET `/observe`
Response includes `display`, `resolution`, `mouse`, `active_window`.

### GET `/screenshot`
Response:
```json
{"image":"<base64-png>","format":"png"}
```

### GET `/mouse`
Response: `{"x":123,"y":456}`

### GET `/windows`
Response: `{"windows":[{"id":"...","name":"...","pid":123}]}`

### GET `/window/active`
Response includes `id`, `name`, `pid`, `geometry`.

### GET `/clipboard`
Response: `{"text":"..."}`

### POST `/click`
Body:
```json
{"x":100,"y":200,"button":"left"}
```
`button`: `left|right|middle|double` (default `left`).

### POST `/move`
Body: `{"x":100,"y":200}`

### POST `/drag`
Body:
```json
{"from_x":10,"from_y":20,"to_x":30,"to_y":40,"button":"left"}
```

### POST `/type`
Body: `{"text":"hello"}`

### POST `/key`
Body: `{"key":"Return"}`  
Key must match `^[A-Za-z0-9_+]+$` (e.g. `Return`, `Escape`, `ctrl+l`).

### POST `/scroll`
Body:
```json
{"x":100,"y":200,"direction":"down","amount":1}
```
`direction`: `up|down|left|right`; `amount`: 1..20.

### POST `/window/focus`
Body: `{"id":"<window-id>"}` or `{"name":"<window-name>"}`

### POST `/launch`
Body: `{"command":"firefox"}`  
Response includes launched `pid`.

### POST `/clipboard`
Body: `{"text":"..."}`

### POST `/bash`
Body:
```json
{"command":"echo ok","timeout":10}
```
`timeout`: 1..120 seconds. Response:
```json
{"stdout":"ok\n","stderr":"","exit_code":0}
```

### POST `/wait`
Body: `{"seconds":1.5}` (clamped to 0..30).

## Smoke Test Result

Checked against running container `debian-kde` on 2026-12-01.

| Endpoint | Result |
|---|---|
| `GET /health` | PASS |
| `GET /info` | PASS |
| `GET /observe` | PASS |
| `GET /screenshot` | PASS |
| `GET /mouse` | PASS |
| `GET /windows` | PASS |
| `GET /window/active` | PASS |
| `GET /clipboard` | PASS |
| `POST /clipboard` | PASS (value set/verified) |
| `POST /bash` | PASS |
| `POST /wait` | PASS |
| `POST /move` | PASS |
| `POST /click` | PASS |
| `POST /key` | PASS |
| `POST /type` | PASS |
| `POST /scroll` | PASS |
| `POST /drag` | PASS |
| `POST /launch` | PASS |
| `POST /window/focus` | PASS |

All 19 authenticated/health-checked endpoints above passed; capability count is 15 as reported by `/info`.
