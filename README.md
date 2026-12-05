# docker-ubuntu-desktop

Ubuntu XFCE desktop exposed in the browser through noVNC and websockify.

## Run locally

Build the image:

```bash
docker build -t docker-ubuntu-desktop .
```

Start it with a username and a unique password (at least 16 characters):

```bash
docker run --rm -p 10000:10000 \
  -e NOVNC_USERNAME=hani \
  -e NOVNC_PASSWORD='replace-with-a-long-unique-password' \
  docker-ubuntu-desktop
```

Open:

```
http://localhost:10000/vnc.html
```

The browser asks for the HTTP Basic Auth username and password before loading noVNC.

## Deploy on Render

Create a Render **Web Service** from this repository and use its Dockerfile. In the service's **Environment** settings, add:

| Key | Value |
| --- | --- |
| `NOVNC_USERNAME` | Your chosen login name |
| `NOVNC_PASSWORD` | A unique password of at least 16 characters |

Leave Render's `PORT` setting at its default (`10000`) unless you have a specific reason to change it. The container binds websockify to `0.0.0.0:$PORT`; Render handles public HTTPS. Open:

```
https://YOUR-SERVICE.onrender.com/vnc.html
```

The noVNC web page and WebSocket endpoint both require HTTP Basic Auth. The VNC server itself listens only on the container's loopback interface; its port is not exposed publicly. Do not commit credentials to this repository.

## Docker Hub

https://hub.docker.com/r/akarita/docker-ubuntu-desktop

## License

MIT License (c) 2023 [Takahashi Akari](https://github.com/takahashi-akari)
