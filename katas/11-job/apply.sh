#!/usr/bin/env bash
# A Job's pod template is immutable once created, so we can't re-apply an edited
# manifest over the existing Job. Delete it (and its Pods) and recreate from the
# edited broken.yaml.
set -uo pipefail
NS="${NS:-katas}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

kubectl -n "$NS" delete job seed --ignore-not-found --wait=true >/dev/null 2>&1
kubectl apply -f "$HERE/broken.yaml" >/dev/null
