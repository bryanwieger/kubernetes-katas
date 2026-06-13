# Picky about nodes

A Deployment **edge** wants its Pod to run on a particular kind of node. But the
Pod never schedules — `kubectl -n katas get pods` shows `Pending`, and unlike
kata 04 it's **not** about resources. The cluster has capacity to spare.

## What to notice
A `nodeSelector` is the simplest way to constrain *where* a Pod runs: it's a set
of label requirements, and the scheduler will only place the Pod on a node that
carries **all** of them. It's a **hard** constraint — no matching node means
`Pending` forever, with `0/N nodes are available: didn't match Pod's node
affinity/selector` in the events.

This Pod demands `disktype=ssd`, but no node in your cluster wears that label.

See the standoff:
`kubectl get nodes --show-labels`            → what labels do nodes actually have?
`kubectl -n katas describe pod -l kata=09`   → Events: `didn't match node selector`

## The node-targeting family (interview-ready)
- **nodeSelector** — simple, exact label match. Hard requirement.
- **node affinity** — same idea but richer: `In/NotIn/Exists`, plus *soft*
  `preferredDuringScheduling` ("try, but schedule anyway if you can't").
- **taints & tolerations** — the inverse: a taint on a node *repels* Pods unless
  the Pod *tolerates* it (how control-plane/GPU nodes stay reserved).
- **pod affinity/anti-affinity** — place relative to *other Pods*, not nodes.

## The fix lives in
`katas/09-node/broken.yaml` — the `nodeSelector`. Either target a label your
nodes have (`kubernetes.io/os: linux`), drop the selector, or label a node to
match. Then `./kata check 9`.
