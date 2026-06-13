#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

ready() { [ "$(kj deploy/app '{.status.readyReplicas}')" = "1" ]; }

if retry 45 ready; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "Deployment 'app' started — the Secret key resolved and the container has its env."
  echo
  info "What you just learned:"
  echo "   • A secretKeyRef names a Secret AND a key inside it. If the key is"
  echo "     missing and not optional, the container never starts —"
  echo "     CreateContainerConfigError, same failure mode as a bad configMapKeyRef."
  echo "   • Read a Secret's KEYS with 'get secret -o jsonpath={.data}'; the values"
  echo "     are base64 (decode with 'base64 -d'). base64 is encoding, not encryption."
  echo "   • Secrets and ConfigMaps inject the same way (env or volume); use Secrets"
  echo "     for credentials so they get RBAC + at-rest-encryption handling."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "Deployment 'app' still isn't Ready."
  echo
  reason="$(kj pods '{.items[?(@.metadata.labels.app=="app")].status.containerStatuses[0].state.waiting.reason}')"
  [ -n "$reason" ] && hint "Container state: ${BOLD}$reason${RESET}"
  hint "Why: kubectl -n $NS describe pod -l kata=07 | grep -A3 Events"
  hint "Keys: kubectl -n $NS get secret db-credentials -o jsonpath='{.data}'"
  exit 1
fi
