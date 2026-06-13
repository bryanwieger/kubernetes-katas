#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

endpoints_ok() {
  local ips
  ips="$(kj endpoints/api '{.subsets[*].addresses[*].ip}')"
  [ -n "$ips" ]
}

if retry 60 endpoints_ok; then
  [ -n "${QUIET:-}" ] && exit 0
  ips="$(kj endpoints/api '{.subsets[*].addresses[*].ip}')"
  pass "Service 'api' now has live Endpoints: $ips"
  echo
  info "What you just learned:"
  echo "   • Services target Pods by LABEL, never by name or IP. The selector is"
  echo "     a query; the matching Pod IPs become the Service's Endpoints."
  echo "   • A selector/label mismatch fails silently — empty Endpoints, no error,"
  echo "     traffic into a black hole. 'kubectl get endpoints <svc>' exposes it."
  echo "   • This loose coupling is the whole point: Pods can be replaced freely"
  echo "     and the Service re-discovers them automatically by their labels."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "Service 'api' still has no Endpoints."
  echo
  hint "Pod labels:     kubectl -n $NS get pods --show-labels"
  hint "Service select: kubectl -n $NS get svc api -o jsonpath='{.spec.selector}'"
  hint "They must match. Fix the selector in broken.yaml."
  exit 1
fi
