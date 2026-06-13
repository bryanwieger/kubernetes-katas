#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

headless() { [ "$(kj svc/web '{.spec.clusterIP}')" = "None" ]; }
ready()    { [ "$(kj statefulset/web '{.status.readyReplicas}')" = "2" ]; }

if retry 10 headless && retry 90 ready; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "Service 'web' is headless and the StatefulSet has 2/2 Pods with stable identities."
  echo
  info "What you just learned:"
  echo "   • A StatefulSet gives Pods stable identity: ordinal names (web-0, web-1),"
  echo "     ordered rollout, and one persistent PVC per Pod from volumeClaimTemplates"
  echo "     (www-web-0, www-web-1) — not a shared volume."
  echo "   • Per-Pod DNS (web-0.web.katas.svc) requires a HEADLESS Service"
  echo "     (clusterIP: None): no virtual IP, no load-balancing — DNS returns each"
  echo "     Pod's own A record. The StatefulSet's serviceName points at it."
  echo "   • Reach for a StatefulSet when WHICH replica you talk to matters"
  echo "     (databases, queues); a Deployment's Pods are interchangeable."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "Stable identity isn't in place yet."
  echo
  ip="$(kj svc/web '{.spec.clusterIP}')"
  hint "Service web clusterIP: ${BOLD}${ip:-<none>}${RESET}  (a headless Service shows 'None')"
  hint "Make it headless: add 'clusterIP: None' to the Service in broken.yaml."
  exit 1
fi
