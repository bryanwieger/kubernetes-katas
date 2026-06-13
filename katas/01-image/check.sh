#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

ready_ok() { [ "$(kj deploy/hello-web '{.status.readyReplicas}')" = "2" ]; }

if retry 60 ready_ok; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "Both replicas of hello-web are Running and Ready."
  echo
  info "What you just learned:"
  echo "   • A Pod can't reach Running if it can't pull its image — it loops in"
  echo "     ImagePullBackOff / ErrImagePull. The container never executes."
  echo "   • 'describe pod' → Events is the fastest path to the real reason. The"
  echo "     cluster writes the failure there in plain English."
  echo "   • An image reference is name:tag (+ optional registry/digest). A wrong"
  echo "     tag is indistinguishable from a missing image — both just fail to pull."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "hello-web doesn't have 2 ready replicas yet."
  echo
  status="$(kj pods '{.items[*].status.containerStatuses[*].state.waiting.reason}')"
  [ -n "$status" ] && hint "Current container state: ${BOLD}$status${RESET}"
  hint "Look here: kubectl -n $NS describe pod -l kata=01   (read the Events)"
  exit 1
fi
