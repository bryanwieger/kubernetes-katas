# No stable identity

A **StatefulSet** named **web** runs two Pods, `web-0` and `web-1`, each with its
own PersistentVolume. The Pods come up `Ready` and the data is there. But the
whole point of a StatefulSet — addressing each Pod by a **stable DNS name** —
doesn't work: `web-0.web.katas.svc.cluster.local` won't resolve.

## What to notice
A StatefulSet gives its Pods **stable identity**: ordinal names (`web-0`,
`web-1`), ordered startup, and a **persistent PVC per Pod** minted from
`volumeClaimTemplates` (`www-web-0`, `www-web-1` — not a shared volume).

But the network identity comes from a **headless Service** — one with
`clusterIP: None`. A headless Service has no virtual IP and does no
load-balancing; instead, DNS returns the **individual Pod A records**, which is
what makes `web-0.web…` addressable. The StatefulSet's `serviceName: web` points
at this Service.

The Service here is a **normal** ClusterIP Service. It hands out one virtual IP
and round-robins — so the per-Pod names a StatefulSet promises never appear.

See it:
`kubectl -n katas get svc web`           → has a CLUSTER-IP (should be `None`)
`kubectl -n katas get pvc`               → www-web-0, www-web-1 (one PVC per Pod)
Test DNS once fixed:
`kubectl -n katas run dns --rm -it --image=busybox:1.36 --restart=Never -- \
   nslookup web-0.web.katas.svc.cluster.local`

## StatefulSet vs Deployment (interview-ready)
- **Deployment**: interchangeable Pods, random names, shared/none storage.
- **StatefulSet**: stable ordinal names, ordered create/delete, one PVC per Pod,
  and a **required headless Service** for per-Pod DNS. Use it for databases,
  queues, anything where *which* replica you talk to matters.

## Note
A Service's `clusterIP` is immutable, so `./kata check 12` recreates the Service
from your edited manifest. Edit and re-check as usual.

## The fix lives in
`katas/12-statefulset/broken.yaml` — the `Service`. Make it headless by adding
`clusterIP: None`, then `./kata check 12`.
