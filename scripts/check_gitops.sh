#!/usr/bin/env bash
set -euo pipefail

expected="${1:?expected replicas}"
label="${2:?label}"
for i in $(seq 1 90); do
  wanted="$(kubectl -n lab14 get deployment lab14-nginx -o jsonpath='{.spec.replicas}' 2>/dev/null || true)"
  ready="$(kubectl -n lab14 get deployment lab14-nginx -o jsonpath='{.status.readyReplicas}' 2>/dev/null || true)"
  sync="$(kubectl -n argocd get application lab14-nginx -o jsonpath='{.status.sync.status}' 2>/dev/null || true)"
  health="$(kubectl -n argocd get application lab14-nginx -o jsonpath='{.status.health.status}' 2>/dev/null || true)"
  if [[ "$wanted" == "$expected" && "$ready" == "$expected" && "$sync" == "Synced" && "$health" == "Healthy" ]]; then
    echo "$label PASS: desired=$wanted ready=$ready sync=$sync health=$health"
    kubectl -n lab14 get deployments,services -o wide
    exit 0
  fi
  if (( i % 10 == 0 )); then echo "$label waiting: desired=$wanted ready=$ready sync=$sync health=$health"; fi
  sleep 3
done
echo "$label FAILED: expected=$expected desired=$wanted ready=$ready sync=$sync health=$health"
kubectl -n argocd describe application lab14-nginx || true
kubectl -n lab14 get all || true
exit 1
