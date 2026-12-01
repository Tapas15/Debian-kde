# Debian KDE Desktop (Docker)

Run a Debian KDE desktop in Docker, accessible in the browser via Selkies/webtop.

## Prerequisites

- Docker Desktop / Docker Engine
- Ports `3000`, `3001`, and `8080` available

## Build

```powershell
docker build -f debian-kde.Dockerfile -t debian-kde .
```

## Run

```powershell
docker run -d --name debian-kde -p 3000:3000 -p 3001:3001 -p 8080:8080 -e PUID=1000 -e PGID=1000 -e TZ=Asia/Dubai -e KDE_CONTROL_TOKEN=change-me -v debian-kde-config:/config --shm-size=1gb debian-kde
```

## Activate Control + Workflow Recording

The control API starts automatically inside the container via s6 when X11 is ready. Set `KDE_CONTROL_TOKEN` at `docker run` time to enable authenticated control endpoints.

```powershell
# Verify control API is active
$h = @{ Authorization = "Bearer change-me" }
Invoke-RestMethod -Uri http://localhost:8080/health
Invoke-RestMethod -Uri http://localhost:8080/info -Headers $h

# Start deterministic workflow recording (visual steps + optional video)
$h = @{ Authorization = "Bearer change-me"; "Content-Type" = "application/json" }
Invoke-RestMethod -Method Post -Uri http://localhost:8080/workflow/start -Headers $h -Body '{"name":"my-flow","video":true}'

# Run actions (each action is recorded with screenshot/state)
Invoke-RestMethod -Method Post -Uri http://localhost:8080/launch -Headers $h -Body '{"command":"chromium --no-sandbox https://www.google.com/search?q=lion"}'
Invoke-RestMethod -Method Post -Uri http://localhost:8080/wait_for -Headers $h -Body '{"condition":{"window_name_contains":"Chromium"},"timeout_ms":20000,"poll_ms":500}'

# Stop recording and inspect artifacts
Invoke-RestMethod -Method Post -Uri http://localhost:8080/workflow/stop -Headers $h -Body '{}'
Invoke-RestMethod -Uri http://localhost:8080/workflows -Headers @{ Authorization = "Bearer change-me" }
```

Workflow artifacts are stored in `/config/workflows/<run_id>/` inside the mounted `debian-kde-config` volume (`run.json`, `events.jsonl`, `shots/`, optional `flow.mp4`).

## Access

- Desktop: http://localhost:3000
- HTTPS desktop: https://localhost:3001
- Control API health: http://localhost:8080/health

## Stop / Remove

```powershell
docker stop debian-kde
docker rm debian-kde
```

## More

- Project details, env vars, API, layout: [Roadmap.md](Roadmap.md)
- Control API tools/capabilities: [Docs/Tool.md](Docs/Tool.md)
