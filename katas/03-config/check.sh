#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

running_ok() { [ "$(kj deploy/greeter '{.status.readyReplicas}')" = "1" ]; }

env_ok() {
  local pod val
  pod="$(kj pods '{.items[?(@.metadata.labels.app=="greeter")].metadata.name}' | awk '{print $1}')"
  [ -n "$pod" ] || return 1
  val="$(kubectl -n "$NS" exec "$pod" -- printenv GREETING 2>/dev/null)"
  [ -n "$val" ]
}

if retry 60 running_ok && retry 20 env_ok; then
  [ -n "${QUIET:-}" ] && exit 0
  pod="$(kj pods '{.items[?(@.metadata.labels.app=="greeter")].metadata.name}' | awk '{print $1}')"
  val="$(kubectl -n "$NS" exec "$pod" -- printenv GREETING 2>/dev/null)"
  pass "greeter is Running and GREETING resolved to: \"$val\""
  echo
  info "What you just learned:"
  echo "   • Config is injected at runtime, not baked into the image. The same"
  echo "     image runs everywhere; the ConfigMap supplies the environment value."
  echo "   • Referencing a missing ConfigMap/Secret key yields"
  echo "     CreateContainerConfigError — the container is never even created."
  echo "   • The fix is to make the reference (name + key) match what exists. Keys"
  echo "     are case-sensitive and must match exactly."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "greeter isn't Running with a populated GREETING yet."
  echo
  reason="$(kj pods '{.items[*].status.containerStatuses[*].state.waiting.reason}')"
  [ -n "$reason" ] && hint "Container state: ${BOLD}$reason${RESET}"
  hint "ConfigMap keys:  kubectl -n $NS get cm greeter-config -o jsonpath='{.data}'"
  hint "Pod's ask:       kubectl -n $NS describe pod -l kata=03 | grep -i greeting"
  exit 1
fi
