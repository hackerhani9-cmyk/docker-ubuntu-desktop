FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt update -y && apt install --no-install-recommends -y xfce4 xfce4-goodies tigervnc-standalone-server novnc websockify sudo xterm init systemd snapd vim net-tools curl wget git tzdata
RUN apt update -y && apt install -y dbus-x11 x11-utils x11-xserver-utils x11-apps
RUN apt install software-properties-common -y
RUN add-apt-repository ppa:mozillateam/ppa -y
RUN echo 'Package: *' >> /etc/apt/preferences.d/mozilla-firefox
RUN echo 'Pin: release o=LP-PPA-mozillateam' >> /etc/apt/preferences.d/mozilla-firefox
RUN echo 'Pin-Priority: 1001' >> /etc/apt/preferences.d/mozilla-firefox
RUN echo 'Unattended-Upgrade::Allowed-Origins:: "LP-PPA-mozillateam:jammy";' | tee /etc/apt/apt.conf.d/51unattended-upgrades-firefox
RUN apt update -y && apt install -y firefox
RUN apt update -y && apt install -y xubuntu-icon-theme
RUN touch /root/.Xauthority

# Render forwards public HTTPS traffic to the HTTP listener on $PORT.
# The VNC server stays on container loopback; websockify protects both
# the noVNC page and its WebSocket endpoint with HTTP Basic Auth.
EXPOSE 10000

CMD ["bash", "-lc", "set -euo pipefail; : \"${NOVNC_USERNAME:?Set NOVNC_USERNAME in Render Environment}\"; : \"${NOVNC_PASSWORD:?Set NOVNC_PASSWORD in Render Environment}\"; if [[ \"${#NOVNC_PASSWORD}\" -lt 16 ]]; then echo 'NOVNC_PASSWORD must contain at least 16 characters' >&2; exit 1; fi; if [[ \"${NOVNC_USERNAME}\" == *:* ]]; then echo 'NOVNC_USERNAME must not contain a colon' >&2; exit 1; fi; PORT=\"${PORT:-10000}\"; mkdir -p /root/.vnc; vncserver :1 -localhost yes -SecurityTypes None -geometry 1024x768 --I-KNOW-THIS-IS-INSECURE; exec websockify --web=/usr/share/novnc/ --auth-plugin=websockify.auth_plugins.BasicHTTPAuth --auth-source=\"${NOVNC_USERNAME}:${NOVNC_PASSWORD}\" --web-auth \"0.0.0.0:${PORT}\" 127.0.0.1:5901"]
