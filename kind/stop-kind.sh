#!/bin/bash
echo "[INFO] Stopping kind"
docker stop $(docker ps -q -f "name=^lab-(worker|control)")
