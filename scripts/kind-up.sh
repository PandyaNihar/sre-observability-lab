#!/usr/bin/env bash
# Creates a kind cluster, loads the app image, deploys the stack and installs Chaos Mesh.
# Needs: docker, kind, kubectl, helm.
set -euo pipefail
cd "$(dirname "$0")/.."
kind get clusters | grep -qx sre-lab || kind create cluster --name sre-lab --config deploy/kubernetes/kind-config.yaml
docker build -t shopdemo:latest .
kind load docker-image shopdemo:latest --name sre-lab
kubectl apply -k deploy/
helm repo add chaos-mesh https://charts.chaos-mesh.org >/dev/null 2>&1 || true
helm repo update >/dev/null
helm upgrade --install chaos-mesh chaos-mesh/chaos-mesh -n chaos-mesh --create-namespace \
  --set chaosDaemon.runtime=containerd --set chaosDaemon.socketPath=/run/containerd/containerd.sock
kubectl -n shop rollout status deploy --timeout=240s
echo "Grafana http://localhost:3000  Prometheus http://localhost:9090  Alertmanager http://localhost:9093  gateway http://localhost:8080"
echo "Alerts received: kubectl -n shop logs deploy/alert-sink -f"
