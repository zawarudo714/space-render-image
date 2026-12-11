# Render machine image for the RunPod pod: tools only, no scene files (user's choice, 2026-12-11). Built by GitHub Actions.
# Base: same family as the first pod (runpod/pytorch:3.1.0-cu1320-torch280-ubuntu2404) without CUDA/torch: 725 MB vs about 7 GB.
FROM runpod/base:3.1.0-ubuntu2404
ENV DEBIAN_FRONTEND=noninteractive NVIDIA_DRIVER_CAPABILITIES=all
RUN apt-get update && apt-get install -y --no-install-recommends wget ca-certificates curl ffmpeg libvulkan1 bc xz-utils && wget -q -O /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb && apt-get install -y /tmp/chrome.deb && rm /tmp/chrome.deb && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://nodejs.org/dist/v22.21.1/node-v22.21.1-linux-x64.tar.xz | tar -xJ -C /opt && ln -sf /opt/node-v22.21.1-linux-x64/bin/node /usr/local/bin/node && ln -sf /opt/node-v22.21.1-linux-x64/bin/npm /usr/local/bin/npm
RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh && uv venv --python 3.13 /opt/venv && uv pip install --python /opt/venv/bin/python bpy==5.2.5 numpy opencv-python-headless OpenEXR scipy pillow zstandard
# Python 3.13 with bpy first on the path for SSH logins only: RunPod's start.sh runs "python -m jupyter" and needs the system Python
RUN echo 'export PATH=/opt/venv/bin:$PATH' > /etc/profile.d/venv.sh && echo 'export PATH=/opt/venv/bin:$PATH' >> /root/.bashrc
# On every start: auto-stop, a Jupyter password for uploads, then RunPod's own start script (see boot.sh)
COPY boot.sh /opt/boot.sh
CMD ["bash", "/opt/boot.sh"]
