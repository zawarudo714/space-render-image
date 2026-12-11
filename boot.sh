#!/bin/bash
# Pod start (the image's CMD). 1) the auto-stop from the volume: stops the pod after 20 idle minutes, so idle time is never billed.
# 2) Jupyter, the laptop's upload route (cloud/jup.py): RunPod's /start.sh starts it only when JUPYTER_PASSWORD is set, so a random
#    one is made here and kept in /root/.jtok (fetched over SSH by the laptop, never printed). 3) RunPod's own start script (SSH, Jupyter).
if [ -f /workspace/bin/idle-stop.sh ]; then setsid nohup bash /workspace/bin/idle-stop.sh > /dev/null 2>&1 < /dev/null & fi
if [ -z "$JUPYTER_PASSWORD" ]; then export JUPYTER_PASSWORD=$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n'); fi
umask 077; printf '%s' "$JUPYTER_PASSWORD" > /root/.jtok
exec /start.sh
