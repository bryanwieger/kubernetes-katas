#!/usr/bin/env bash
# A PVC's storageClassName is immutable, so we can't just re-apply over an
# existing Pending claim. Tear down the Deployment and PVC, then recreate from
# the (edited) manifest. The Deployment goes first so nothing is mounting the PVC.
set -uo pipefail
NS="${NS:-katas}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

kubectl -n "$NS" delete deployment vault --ignore-not-found --wait=true >/dev/null 2>&1
kubectl -n "$NS" delete pvc vault-data --ignore-not-found --wait=true >/dev/null 2>&1
kubectl apply -f "$HERE/broken.yaml" >/dev/null
