#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

ready_ok()     { [ "$(kj deploy/frontend '{.status.readyReplicas}')" = "2" ]; }
endpoints_ok() { [ -n "$(kj endpoints/frontend '{.subsets[*].addresses[*].ip}')" ]; }

if retry 70 ready_ok && endpoints_ok; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "Both frontend Pods are READY 1/1 and the Service has Endpoints."
  echo
  info "What you just learned:"
  echo "   • Running ≠ Ready. A readiness probe gates whether a Pod receives"
  echo "     traffic. Until it passes, the Pod is kept out of the Service's"
  echo "     Endpoints — alive but quarantined, with no error in the STATUS column."
  echo "   • Always check the READY column, not just STATUS. '0/1 Running' is the"
  echo "     fingerprint of a failing readiness probe."
  echo "   • Readiness fail → removed from traffic (kept running). Liveness fail →"
  echo "     the container is restarted. Different probes, different consequences."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "frontend Pods aren't both Ready yet."
  echo
  ready="$(kj deploy/frontend '{.status.readyReplicas}')"
  hint "Ready replicas: ${BOLD}${ready:-0}/2${RESET}"
  hint "Why: kubectl -n $NS describe pod -l kata=05 | grep -i 'readiness'"
  hint "Match the probe port to the port the container actually serves on."
  exit 1
fi
