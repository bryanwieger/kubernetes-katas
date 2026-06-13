#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

SA="system:serviceaccount:$NS:pod-reader"

can_list() { [ "$(kubectl -n "$NS" auth can-i list pods --as="$SA" 2>/dev/null)" = "yes" ]; }
ready()    { [ "$(kj deploy/lister '{.status.readyReplicas}')" = "1" ]; }

if retry 10 can_list && retry 45 ready; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "ServiceAccount 'pod-reader' can now list pods, and 'lister' is Running."
  echo
  info "What you just learned:"
  echo "   • Every Pod has an identity (a ServiceAccount). RBAC decides what that"
  echo "     identity may do: a Role lists verbs×resources, a RoleBinding grants"
  echo "     the Role to a subject. Auth(n) = who you are; RBAC = what you can do."
  echo "   • 'kubectl auth can-i <verb> <resource> --as=<user>' answers the exact"
  echo "     question the API server asks — the fastest way to debug a 403."
  echo "   • Role/RoleBinding are namespaced; ClusterRole/ClusterRoleBinding are"
  echo "     cluster-wide. A binding's roleRef is immutable (delete to repoint)."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "The ServiceAccount still can't list pods."
  echo
  hint "Authorization: kubectl -n $NS auth can-i list pods --as=$SA"
  hint "Role grants:   kubectl -n $NS describe role pod-reader"
  hint "Denial:        kubectl -n $NS logs deploy/lister"
  exit 1
fi
