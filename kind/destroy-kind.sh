#!/bin/bash
warning="[WARNING] this script DELETES ALL DATA (PERSISTENT VOLUMES) of KinD. Intended ONLY for a fresh start. Confirm? (yes/no): "
read -p "$warning" confirm

if [[ "$confirm" != "yes" ]]; then
    echo "Operation cancelled"
    exit 0
fi

echo "[INFO] Destroying kind cluster"
if kind get clusters | grep -q "lab"; then
    kind delete cluster --name lab
fi

echo "[INFO] Deleting persistent data"
rm -rf kind-data

echo "[INFO] Deleting kubeconfig and token"
rm -rf auth
