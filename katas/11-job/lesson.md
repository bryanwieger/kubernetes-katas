# Never finishes

A **Job** named **seed** is supposed to seed a database once and then be done.
But it never completes: `kubectl -n katas get job seed` shows `COMPLETIONS 0/1`
and its Pod just keeps running. Nothing errors — it simply never *ends*.

## What to notice
A Deployment keeps a process **running**; a Job runs a process **to
completion**. A Job is finished when its Pod's main container **exits 0**. Until
then the Job is `Active`, waiting.

This container prints a message and then `sleep infinity` — it never exits, so
the Job waits forever. That's the classic category error: a long-lived process
was handed to a Job. (If the command had exited *non-zero*, you'd see the other
failure mode — retries up to `backoffLimit`, then `Failed`.)

See it:
`kubectl -n katas get job seed`              → COMPLETIONS 0/1, AGE climbing
`kubectl -n katas get pods -l app=seed`      → the Pod is Running, not Completed
`kubectl -n katas logs job/seed`             → it printed, then hung

## Jobs & CronJobs (interview-ready)
- **Completion**: success = container exits 0. `completions`/`parallelism` run a
  batch of N; `backoffLimit` caps retries before the Job is marked `Failed`.
- **restartPolicy** must be `Never` or `OnFailure` — **`Always` is invalid** for
  a Job (that's a Deployment thing).
- A **CronJob** is a Job on a schedule: it stamps out a new Job per cron tick
  (`schedule: "*/5 * * * *"`), keeping a history of recent runs.

## Note
A Job's pod template is immutable, so `./kata check 11` deletes and recreates the
Job from your edited manifest. Just edit and re-check as usual.

## The fix lives in
`katas/11-job/broken.yaml` — the container `command`. Make it do its work and
**exit 0** instead of sleeping forever, then `./kata check 11`.
