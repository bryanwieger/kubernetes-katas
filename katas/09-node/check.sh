#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

scheduled() { [ "$(kj deploy/edge '{.status.readyReplicas}')" = "1" ]; }

if retry 45 scheduled; then
  [ -n "${QUIET:-}" ] && exit 0
  node="$(kj pods '{.items[?(@.metadata.labels.app=="edge")].spec.nodeName}')"
  pass "edge scheduled onto node '$node' and is Running."
  echo
  info "What you just learned:"
  echo "   • nodeSelector is a HARD constraint: the scheduler places the Pod only"
  echo "     on a node carrying every label you list. No match → Pending forever,"
  echo "     even with plenty of free capacity (a different cause than kata 04)."
  echo "   • Nodes carry labels (built-in like kubernetes.io/os, or ones you add"
  echo "     with 'kubectl label node'). Selectors query those labels."
  echo "   • The wider family: node affinity (richer + soft 'preferred' rules),"
  echo "     taints/tolerations (nodes repel Pods), pod (anti-)affinity (place"
  echo "     relative to other Pods)."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "edge still isn't scheduled."
  echo
  phase="$(kj pods '{.items[?(@.metadata.labels.app=="edge")].status.phase}')"
  [ -n "$phase" ] && hint "Pod phase: ${BOLD}$phase${RESET}"
  hint "Node labels: kubectl get nodes --show-labels"
  hint "Why: kubectl -n $NS describe pod -l kata=09 | grep -A3 Events"
  exit 1
fi
