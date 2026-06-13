# An agent on every node

A **DaemonSet** named **node-agent** is meant to run a copy of a small agent on
**every node** — the pattern you'd use for a log shipper, metrics collector, or
CNI plugin. But nothing is running: `kubectl -n katas get ds node-agent` shows
`DESIRED 0  READY 0`. Not one node got the agent.

## What to notice
A DaemonSet is not about a replica *count* — it ties Pods to **nodes**. The
controller looks at every node, and for each one that matches the template's
scheduling rules it runs exactly one Pod. Add a node later and it gets the agent
automatically; drain a node and its Pod goes away.

`DESIRED` is therefore "how many nodes match", not a number you set. Here it's
`0`, which means the template's `nodeSelector` matches **no node at all** — so
there's nothing to be ready.

This DaemonSet requires `node-role.kubernetes.io/worker=true`, a label your
nodes don't carry.

See it:
`kubectl -n katas get ds node-agent`   → DESIRED 0 (the smoking gun)
`kubectl get nodes --show-labels`       → no node has that worker label

## DaemonSet gotchas (interview-ready)
- **Tolerations**, not just selectors: to run on *tainted* nodes (e.g. the
  control plane), a DaemonSet Pod must **tolerate** those taints — that's how
  system agents land everywhere. A missing toleration silently skips nodes.
- No `replicas` field; scale is the cluster's node count.
- Updates roll via `updateStrategy` (`RollingUpdate` / `OnDelete`).

## The fix lives in
`katas/10-daemonset/broken.yaml` — the `nodeSelector`. Target a label every node
has (`kubernetes.io/os: linux`) or remove it so the agent runs cluster-wide.
Then `./kata check 10`.
