#!/bin/bash
warning="[WARNING] this script DELETES ALL DATA (PERSISTENT VOLUMES) of LGMP. Intended ONLY for a fresh start. Confirm? (yes/no): "
read -p "$warning" confirm

if [[ "$confirm" != "yes" ]]; then
    echo "Operation cancelled"
    exit 0
fi

echo "[INFO] Removing the LGMP compose with persistent data"
docker compose down -v
