#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

client_ready() { [ "$(kj deploy/client '{.status.readyReplicas}')" = "1" ]; }
web_ready()    { [ "$(kj deploy/web '{.status.readyReplicas}')" = "1" ]; }

# The policy must explicitly allow DNS (port 53) somewhere in its egress rules.
dns_allowed() {
  kubectl -n "$NS" get networkpolicy client-egress -o jsonpath='{.spec.egress[*].ports[*].port}' 2>/dev/null \
    | tr ' ' '\n' | grep -qx 53
}

# And the client must actually be able to reach web (resolve + connect).
reachable() {
  kubectl -n "$NS" exec deploy/client -- sh -c 'wget -T 4 -q -O- http://web >/dev/null 2>&1'
}

if retry 30 client_ready && retry 30 web_ready && dns_allowed && retry 30 reachable; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "Egress policy now allows DNS, and the client can reach 'web'."
  echo
  info "What you just learned:"
  echo "   • A NetworkPolicy is default-ALLOW until it selects a Pod — then that"
  echo "     direction becomes default-DENY and only listed rules pass. There is"
  echo "     no 'deny' rule; you allow exactly what's needed."
  echo "   • Lock down egress and you must allow DNS (UDP+TCP 53 to kube-system),"
  echo "     or names never resolve and every connection dies before it starts —"
  echo "     the #1 NetworkPolicy gotcha."
  echo "   • Policies are only enforced by a policy-aware CNI (e.g. Calico);"
  echo "     the default minikube CNI ignores them."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "The client still can't reach 'web' (or DNS isn't allowed by the policy)."
  echo
  if ! dns_allowed; then
    hint "The egress policy has no rule allowing port 53 — add the DNS rule (see solution.yaml)."
  fi
  hint "Test:  kubectl -n $NS exec deploy/client -- wget -T3 -qO- http://web"
  hint "If the fix is correct but this still fails, your CNI may not enforce"
  hint "NetworkPolicy — recreate the cluster with: ${CYAN}minikube start --cni=calico${RESET}"
  exit 1
fi
