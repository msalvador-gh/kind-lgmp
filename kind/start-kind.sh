#!/bin/bash
echo "[INFO] Starting kind"
docker start $(docker ps -a | grep -e ".*lab-[worker|control].*" | cut -d ' ' -f 1)
