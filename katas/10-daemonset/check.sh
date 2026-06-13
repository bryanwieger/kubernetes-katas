#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

rollout_ok() {
  local d r
  d="$(kj ds/node-agent '{.status.desiredNumberScheduled}')"
  r="$(kj ds/node-agent '{.status.numberReady}')"
  [ -n "$d" ] && [ "$d" -ge 1 ] && [ "$r" = "$d" ]
}

if retry 45 rollout_ok; then
  [ -n "${QUIET:-}" ] && exit 0
  d="$(kj ds/node-agent '{.status.desiredNumberScheduled}')"
  pass "DaemonSet 'node-agent' is running on all $d matching node(s) — DESIRED == READY."
  echo
  info "What you just learned:"
  echo "   • A DaemonSet runs ONE Pod per matching node — for log shippers, node"
  echo "     exporters, CNI agents. There's no replica count; DESIRED == the number"
  echo "     of nodes that match the template's scheduling rules."
  echo "   • A nodeSelector that matches no node yields DESIRED 0 — the agent runs"
  echo "     nowhere, quietly. Add a node and a matching DaemonSet adopts it."
  echo "   • To cover tainted nodes (e.g. the control plane), the Pod must TOLERATE"
  echo "     those taints — the usual reason a system agent skips some nodes."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "node-agent isn't running on every node yet."
  echo
  d="$(kj ds/node-agent '{.status.desiredNumberScheduled}')"
  r="$(kj ds/node-agent '{.status.numberReady}')"
  hint "DaemonSet status: DESIRED=${d:-?} READY=${r:-?}  (DESIRED 0 = selector matches no node)"
  hint "Node labels: kubectl get nodes --show-labels"
  exit 1
fi
