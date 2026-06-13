#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

pvc_bound() { [ "$(kj pvc/vault-data '{.status.phase}')" = "Bound" ]; }
pod_ready() { [ "$(kj deploy/vault '{.status.readyReplicas}')" = "1" ]; }

if retry 60 pvc_bound && retry 40 pod_ready; then
  [ -n "${QUIET:-}" ] && exit 0
  vol="$(kj pvc/vault-data '{.spec.volumeName}')"
  sc="$(kj pvc/vault-data '{.spec.storageClassName}')"
  pass "PVC 'vault-data' is Bound (class: ${sc:-<default>}, volume: $vol) and vault is Running."
  echo
  info "What you just learned:"
  echo "   • Persistent storage is PV (the disk) + PVC (the claim) + StorageClass"
  echo "     (the auto-provisioner). A PVC binds to a PV that satisfies it."
  echo "   • Naming a StorageClass that doesn't exist leaves the PVC Pending, and"
  echo "     any Pod mounting it can't start — it waits on storage that never comes."
  echo "   • A PVC's storageClassName is immutable once created: to change it you"
  echo "     delete and recreate the claim (which is what the checker did for you)."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "Storage isn't ready yet."
  echo
  phase="$(kj pvc/vault-data '{.status.phase}')"
  hint "PVC phase: ${BOLD}${phase:-missing}${RESET}"
  hint "Available classes: $(kubectl get storageclass -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)"
  hint "Why: kubectl -n $NS describe pvc vault-data | grep -A3 Events"
  exit 1
fi
