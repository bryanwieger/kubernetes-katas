#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

HOSTNAME_RULE="app.kata.test"
LOCAL_PORT=18080

# Is an ingress-nginx controller installed? (the kata's IngressClass is "nginx")
controller_present() { kubectl get ingressclass nginx >/dev/null 2>&1; }

if ! controller_present; then
  [ -n "${QUIET:-}" ] && exit 1
  fail "No ingress controller found (IngressClass 'nginx' is missing)."
  echo
  hint "This kata needs a real controller. Enable it, then re-check:"
  hint "  ${CYAN}minikube addons enable ingress${RESET}"
  hint "  ${CYAN}./kata check 13${RESET}"
  exit 1
fi

# Reach the controller via the API server (works on any OS/driver, unlike the
# node IP, which isn't routable from a macOS/Windows docker-driver host).
kubectl -n ingress-nginx port-forward --address=127.0.0.1 \
  svc/ingress-nginx-controller "${LOCAL_PORT}:80" >/dev/null 2>&1 &
PF_PID=$!
trap 'kill "$PF_PID" >/dev/null 2>&1' EXIT

# Wait for the tunnel to start accepting connections (any HTTP status is fine).
for _ in $(seq 1 20); do
  curl -s -o /dev/null -m 2 "http://127.0.0.1:${LOCAL_PORT}/" 2>/dev/null && break
  sleep 0.5
done

http_ok() {
  [ "$(curl -s -o /dev/null -m 5 -w '%{http_code}' \
        -H "Host: $HOSTNAME_RULE" "http://127.0.0.1:${LOCAL_PORT}/" 2>/dev/null)" = "200" ]
}

if retry 60 http_ok; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "GET http://$HOSTNAME_RULE/ returned 200 through the Ingress."
  echo
  info "What you just learned:"
  echo "   • An Ingress is L7 HTTP routing: it matches host + path and forwards to"
  echo "     a Service and PORT. It's inert without an ingress controller acting"
  echo "     on it (and an IngressClass selecting which controller)."
  echo "   • A 503 means the controller matched the rule but had no healthy"
  echo "     upstream — classically a backend service/port mismatch, as here."
  echo "   • Service = L4 VIP for Pods; Ingress = L7 router in front of Services"
  echo "     (host/path rules, TLS, one entry point fanning out to many Services)."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "The app still isn't reachable through the Ingress (expected HTTP 200)."
  echo
  code="$(curl -s -o /dev/null -m 5 -w '%{http_code}' -H "Host: $HOSTNAME_RULE" "http://127.0.0.1:${LOCAL_PORT}/" 2>/dev/null)"
  hint "Through the controller, GET / returned: ${BOLD}${code:-no response}${RESET} (503 = bad/empty upstream)"
  hint "Rule:    kubectl -n $NS describe ingress web"
  hint "Backend: the rule's service port must match 'kubectl -n $NS get svc web'."
  exit 1
fi
