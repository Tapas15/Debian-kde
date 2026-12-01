# Debian KDE Control API Tools

This document describes the control interface for the `debian-kde` container.

## Summary

- **KDE control capabilities** (reported by `GET /info`): **18**
- **KDE HTTP API endpoints implemented**: **27** (1 health + 10 GET + 16 POST)
- **Kilo agent tools available in this chat environment**: **28** (separate from KDE capabilities)

## Access

- **Desktop UI**: `http://localhost:3000/` (Selkies/webtop)
- **Control API**: `http://localhost:8080`
- **Auth**: `Authorization: Bearer <KDE_CONTROL_TOKEN>` for all endpoints except `/health`
- **Env vars**: `KDE_CONTROL_TOKEN` or `SANDBAR_TOKEN` enables auth; `CONTROL_PORT` (default `8080`); `DISPLAY` (default `:1`)

---

## KDE Control Capabilities (18)

These are the capabilities returned by `GET /info`. They represent what the KDE desktop control API can do.

| Capability | Endpoint(s) | Method | What it does |
|---|---|---|---|
| `screenshot` | `/screenshot` | GET | Captures desktop PNG as base64; supports `pointer=1` and click-target markers via `mark_x,mark_y,mark_style`. |
| `click` | `/click` | POST | Moves mouse to `x,y` and clicks (`left/right/middle/double`). |
| `type` | `/type` | POST | Types text into the focused desktop element via `xdotool type`. |
| `key` | `/key` | POST | Sends a key/chord via `xdotool key` (regex `^[A-Za-z0-9_+\-]+$`). |
| `scroll` | `/scroll` | POST | Moves to `x,y` and scrolls `up/down/left/right` by `amount`. |
| `bash` | `/bash` | POST | Runs a shell command in the container with timeout; returns stdout/stderr/exit code. |
| `mouse` | `/mouse` | GET | Returns current mouse X/Y coordinates. |
| `move` | `/move` | POST | Moves mouse pointer to `x,y`. |
| `drag` | `/drag` | POST | Drags from `from_x,from_y` to `to_x,to_y` with selected button. |
| `windows` | `/windows` | GET | Lists visible windows with id, name, and pid. |
| `active_window` | `/window/active` | GET | Returns active window id, name, pid, and geometry. |
| `focus_window` | `/window/focus` | POST | Focuses a window by `id` or `name`. |
| `launch` | `/launch` | POST | Launches a command in background (`nohup bash -lc ...`). |
| `clipboard` | `/clipboard` | GET/POST | Reads clipboard text or sets clipboard text. |
| `wait` | `/wait` | POST | Sleeps for `seconds` (clamped to 0..30). |
| `wait_for` | `/wait_for` | POST | Polls deterministic conditions (active window name/id, screen hash change) until matched or timeout. |
| `observe` | `/observe` | GET | Returns deterministic snapshot: display, resolution, mouse, active window. |
| `workflow` | `/workflow/*`, `/workflows*` | GET/POST | Records deterministic visual workflows: action log, step screenshots, optional ffmpeg video, and artifacts. |

## KDE HTTP API Endpoints (27)

| Endpoint | Method | Auth | Description |
|---|---|---:|---|
| `/health` | GET | No | Liveness check, returns `{"status":"ok"}`. |
| `/info` | GET | Yes | Display, resolution, capability list. |
| `/observe` | GET | Yes | Snapshot: display, resolution, mouse, active window. |
| `/screenshot` | GET | Yes | Base64 PNG screenshot. Supports `?pointer=1` and optional `mark_x,mark_y,mark_style=click|move|drag`. |
| `/mouse` | GET | Yes | Current mouse coordinates. |
| `/windows` | GET | Yes | Visible windows. |
| `/window/active` | GET | Yes | Active window details. |
| `/clipboard` | GET | Yes | Read clipboard text. |
| `/workflow/status` | GET | Yes | Active workflow recording status. |
| `/workflows` | GET | Yes | List recorded workflows. |
| `/workflows/<id>` | GET | Yes | Workflow metadata and events. |
| `/workflows/<id>/artifact/<path>` | GET | Yes | Download workflow artifact (screenshot/video/jsonl/log). |
| `/click` | POST | Yes | Click at coordinates. |
| `/move` | POST | Yes | Move mouse. |
| `/drag` | POST | Yes | Drag mouse. |
| `/type` | POST | Yes | Type text. |
| `/key` | POST | Yes | Send key/chord. |
| `/scroll` | POST | Yes | Scroll. |
| `/window/focus` | POST | Yes | Focus window by id/name. |
| `/launch` | POST | Yes | Launch background command. |
| `/clipboard` | POST | Yes | Set clipboard text. |
| `/bash` | POST | Yes | Run shell command. |
| `/wait` | POST | Yes | Wait/sleep. |
| `/wait_for` | POST | Yes | Wait for deterministic condition (window name/id or screen hash change). |
| `/workflow/start` | POST | Yes | Start workflow recording; optional `video:true`, `fps`. |
| `/workflow/step` | POST | Yes | Add manual step/checkpoint with screenshot. |
| `/workflow/stop` | POST | Yes | Stop workflow recording and finalize artifacts. |

> Note: `/clipboard` appears once as capability but has GET and POST endpoints. Workflow recording stores artifacts under `/config/workflows/<id>/` (`run.json`, `events.jsonl`, `shots/`, optional `flow.mp4`).

## KDE API Request Examples

```powershell
$token = "change-me"
$h = @{ Authorization = "Bearer $token"; "Content-Type" = "application/json" }

# Observe
Invoke-RestMethod -Uri http://localhost:8080/observe -Headers @{ Authorization = "Bearer $token" }

# Click
Invoke-RestMethod -Method Post -Uri http://localhost:8080/click -Headers $h -Body '{"x":500,"y":300,"button":"left"}'

# Bash
Invoke-RestMethod -Method Post -Uri http://localhost:8080/bash -Headers $h -Body '{"command":"echo ok","timeout":10}'
```

---

## Kilo Agent Tools (28)

These are tools available to the Kilo agent in this chat session. They are **not** KDE desktop capabilities; they are used to inspect/edit files, run commands, manage tasks, and interact with services like the KDE control API.

| # | Tool | What it does |
|---:|---|---|
| 1 | `agent_manager` | Inspect/manage Agent Manager sessions: list, prompt, stop, move, answer; can also start Agent Manager sessions when explicitly requested. |
| 2 | `agent_manager_models` | Searches available models and reasoning variants for Agent Manager or task subagents. |
| 3 | `background_process` | Starts/monitors/manages long-running background processes (`start`, `monitor`, `list`, `status`, `logs`, `stop`, `restart`). |
| 4 | `bash` | Executes shell commands in the local workspace environment. |
| 5 | `board_post` | Posts structured coordination messages to the shared task board. |
| 6 | `board_read` | Reads shared task board messages/history. |
| 7 | `cancel_wakeup` | Lists or cancels scheduled wakeups for this session. |
| 8 | `chart` | Renders Chart.js data visualizations. |
| 9 | `cron_create` | Creates recurring or one-shot scheduled cron/wakeup tasks. |
| 10 | `cron_delete` | Deletes a scheduled cron task by id. |
| 11 | `cron_list` | Lists scheduled cron tasks for the session. |
| 12 | `edit` | Performs exact string replacements in existing files. |
| 13 | `glob` | Finds files by glob pattern. |
| 14 | `goal` | Starts or resumes a session goal. |
| 15 | `goal_report` | Reports an active goal as complete or blocked. |
| 16 | `grep` | Searches file contents with regex or plain text. |
| 17 | `kilo_local_recall` | Searches or reads past local project sessions/worktrees. |
| 18 | `open_plan` | Opens a saved plan in the client document viewer. |
| 19 | `question` | Asks the user structured questions and collects answers. |
| 20 | `read` | Reads files/directories from the local filesystem. |
| 21 | `schedule_wakeup` | Schedules a one-time future wakeup for this session. |
| 22 | `skill` | Loads a specialized skill's instructions. |
| 23 | `suggest` | Suggests a local code review action after implementation work. |
| 24 | `task` | Launches specialized subagents for complex/multistep work. |
| 25 | `todowrite` | Creates/updates structured todo lists for the session. |
| 26 | `webfetch` | Fetches and converts web page content. |
| 27 | `websearch` | Performs real-time web search. |
| 28 | `write` | Writes/overwrites files on the local filesystem. |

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
| `POST /clipboard` | PASS |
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



