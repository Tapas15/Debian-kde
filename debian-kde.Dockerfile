# Standalone Debian KDE desktop (browser-accessible via Selkies/Webtop)
# No Sandbar agent/services - just the desktop you can control with mouse/keyboard.

FROM lscr.io/linuxserver/webtop:debian-kde

# Desktop control dependencies + common utilities
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl git wget nano python3 xdotool scrot ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Custom control API (installed at build time; started by s6 at container boot)
COPY debian/control-api.py /usr/local/bin/control-api.py
COPY debian/s6-services/control-api /custom-services.d/control-api
RUN chmod 0755 /usr/local/bin/control-api.py /custom-services.d/control-api

# Selkies web desktop (3000/3001) + control API (8080)
EXPOSE 3000 3001 8080

# Persistent home/config volume (lsio convention)
VOLUME /config
