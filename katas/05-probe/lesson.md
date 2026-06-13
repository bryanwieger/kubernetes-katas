# Running but unreachable

A Deployment **frontend** has 2 replicas. Run `kubectl -n katas get pods` and
they look almost fine: STATUS says `Running`. But look at the **READY** column —
it stubbornly shows `0/1`. The Service in front of them has no Endpoints, so no
traffic ever arrives.

The container is alive. The app inside is serving. So why won't Kubernetes call
it Ready?

## What to notice
**Running ≠ Ready.** A **readiness probe** decides whether a Pod should receive
traffic. Until the probe passes, Kubernetes keeps the Pod OUT of its Service's
Endpoints — running, but quarantined. A misconfigured probe (wrong port, wrong
path) can never pass, so the Pod is Ready: never.

This probe checks the wrong port. nginx serves on port **80**, but the probe is
knocking on a door nobody's listening at.

Investigate:
`kubectl -n katas get pods`                  → Running, but READY 0/1
`kubectl -n katas describe pod -l kata=05`   → Events: "Readiness probe failed: ...
                                                connection refused"

Your mission: make both replicas reach `READY 1/1` so the Service gets Endpoints.

## The fix lives in
`katas/05-probe/broken.yaml` — under `readinessProbe.httpGet.port`. Edit, then
`./kata check 5`.
