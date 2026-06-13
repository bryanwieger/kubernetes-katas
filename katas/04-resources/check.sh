#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

scheduled_ok() { [ "$(kj deploy/cruncher '{.status.readyReplicas}')" = "1" ]; }

if retry 60 scheduled_ok; then
  [ -n "${QUIET:-}" ] && exit 0
  node="$(kj pods '{.items[?(@.metadata.labels.app=="cruncher")].spec.nodeName}')"
  mem="$(kj pods '{.items[?(@.metadata.labels.app=="cruncher")].spec.containers[0].resources.requests.memory}')"
  pass "cruncher scheduled onto node '$node' (requesting $mem) and is Running."
  echo
  info "What you just learned:"
  echo "   • The scheduler places Pods using their resource REQUESTS as a"
  echo "     reservation. If no node has that much free, the Pod stays Pending —"
  echo "     forever, silently, with the container perfectly healthy."
  echo "   • 'describe pod' Events spell it out: 'Insufficient memory'. Right-size"
  echo "     the request to what the workload actually needs and a node can give."
  echo "   • request = scheduling reservation; limit = runtime ceiling (exceed a"
  echo "     memory limit → OOMKilled; exceed a CPU limit → throttled)."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "cruncher still isn't scheduled."
  echo
  phase="$(kj pods '{.items[?(@.metadata.labels.app=="cruncher")].status.phase}')"
  [ -n "$phase" ] && hint "Pod phase: ${BOLD}$phase${RESET}"
  hint "Why: kubectl -n $NS describe pod -l kata=04 | grep -A3 Events"
  hint "Lower resources.requests.memory in broken.yaml."
  exit 1
fi
