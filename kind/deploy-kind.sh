#!/bin/bash
if ! kind get clusters | grep -q "lab"; then
    echo "[INFO] Deploying kind cluster"
    kind create cluster --config kind-cluster.yaml --name lab
fi
kubectl config use-context kind-lab

echo "Nodes:"
kind get nodes --name lab
echo

echo "[INFO] Creating a kubeconfig readable by docker compose"
mkdir -p auth
chmod 700 auth
rm -f auth/prometheus-kubeconfig.yaml
kind get kubeconfig --name lab --internal > auth/prometheus-kubeconfig.yaml
chmod 600 auth/prometheus-kubeconfig.yaml
echo

echo "[INFO] Configuring rbac for prometheus"
kubectl create namespace monitoring
kubectl apply -f rbac/prometheus-kind.yaml
echo

echo "[INFO] Creating service account token"
rm -f auth/prometheus-token
kubectl create token prometheus \
    -n monitoring \
    --duration=8760h > auth/prometheus-token
chmod 600 auth/prometheus-token
echo
