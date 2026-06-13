#!/usr/bin/env bash
# Shared helpers for the Kubernetes katas. Sourced by ./kata and every check.sh.

NS="${NS:-katas}"

# --- colors (disabled if not a tty) ---
if [ -t 1 ]; then
  BOLD=$'\033[1m'; DIM=$'\033[2m'; RESET=$'\033[0m'
  RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'
  BLUE=$'\033[34m'; CYAN=$'\033[36m'; MAGENTA=$'\033[35m'
else
  BOLD=''; DIM=''; RESET=''; RED=''; GREEN=''; YELLOW=''; BLUE=''; CYAN=''; MAGENTA=''
fi

pass()  { printf "%s\n" "${GREEN}${BOLD}✓  $*${RESET}"; }
fail()  { printf "%s\n" "${RED}${BOLD}✗  $*${RESET}"; }
info()  { printf "%s\n" "${CYAN}•  $*${RESET}"; }
hint()  { printf "%s\n" "${YELLOW}↳  $*${RESET}"; }
rule()  { printf "%s\n" "${DIM}────────────────────────────────────────────────────────────${RESET}"; }

# retry <timeout_seconds> <command...> — returns 0 as soon as the command succeeds.
# CHECK_TIMEOUT, if set, overrides the per-call timeout (0 = check exactly once).
retry() {
  local timeout="$1"; shift
  [ -n "${CHECK_TIMEOUT:-}" ] && timeout="$CHECK_TIMEOUT"
  local deadline=$(( SECONDS + timeout ))
  until "$@"; do
    [ "$SECONDS" -ge "$deadline" ] && return 1
    sleep 2
  done
  return 0
}

# kj <resource> <jsonpath> — short kubectl get -o jsonpath in the kata namespace.
kj() {
  local res="$1" path="$2"
  kubectl -n "$NS" get $res -o jsonpath="$path" 2>/dev/null
}
