#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

completed() { [ "$(kj job/seed '{.status.succeeded}')" = "1" ]; }

if retry 45 completed; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "Job 'seed' ran to completion — COMPLETIONS 1/1."
  echo
  info "What you just learned:"
  echo "   • A Job runs to COMPLETION: it's done when the container exits 0. A"
  echo "     Deployment keeps a process up; a Job finishes and stops. A never-"
  echo "     exiting command (sleep infinity) leaves a Job Active forever."
  echo "   • A non-zero exit instead triggers retries up to backoffLimit, then the"
  echo "     Job is marked Failed. restartPolicy must be Never or OnFailure —"
  echo "     never Always."
  echo "   • A CronJob is just a Job on a schedule, creating one Job per tick."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "Job 'seed' hasn't completed."
  echo
  s="$(kj job/seed '{.status.succeeded}')"; a="$(kj job/seed '{.status.active}')"
  hint "Job status: succeeded=${s:-0} active=${a:-0}  (a Job completes when its container exits 0)"
  hint "Watch it:  kubectl -n $NS get job seed -w"
  hint "Logs:      kubectl -n $NS logs job/seed"
  exit 1
fi
