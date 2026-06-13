#!/usr/bin/env bash
# A Service's clusterIP is immutable, so we can't flip an existing ClusterIP
# Service to headless (clusterIP: None) with a plain apply. Delete the Service
# and recreate it from the edited manifest; the StatefulSet (and its per-Pod
# PVCs) are applied in place and survive.
set -uo pipefail
NS="${NS:-katas}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

kubectl -n "$NS" delete service web --ignore-not-found --wait=true >/dev/null 2>&1
kubectl apply -f "$HERE/broken.yaml" >/dev/null
