#!/usr/bin/env bash
set -euo pipefail
kubectl -n lab14 port-forward service/lab14-nginx 18080:80 > /tmp/lab14-forward.log 2>&1 &
pf=$!
trap 'kill "$pf" 2>/dev/null || true' EXIT
for i in $(seq 1 45); do
  if curl --silent --show-error --fail --max-time 2 http://127.0.0.1:18080/ > /tmp/lab14-index.html 2>/dev/null; then
    if grep -q "Welcome to nginx" /tmp/lab14-index.html; then
      echo "HTTP CHECK PASS: nginx returns welcome page"
      exit 0
    fi
  fi
  sleep 2
done
echo "HTTP CHECK FAILED"
cat /tmp/lab14-forward.log || true
exit 1
