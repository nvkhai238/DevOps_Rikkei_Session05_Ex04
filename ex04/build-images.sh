#!/usr/bin/env bash
# Build the boot jar and the Docker image of every service: quickbite-<service>:latest
set -euo pipefail
cd "$(dirname "$0")"
for svc in user-service restaurant-service order-service notification-service; do
  echo ">>> $svc"
  (cd "$svc" && ./gradlew -q bootJar && docker build -q -t "quickbite-$svc:latest" .)
done
