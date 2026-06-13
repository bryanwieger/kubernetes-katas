# Forbidden

A Deployment **lister** runs a tiny pod whose only job is to call the Kubernetes
API and `kubectl get pods` in the `katas` namespace. It authenticates as the
**ServiceAccount** `pod-reader`. But the pod is stuck in `CrashLoopBackOff`:
`kubectl -n katas logs deploy/lister` shows `pods is forbidden`.

## What to notice
Every Pod runs as a **ServiceAccount** (its identity to the API server). What
that identity is *allowed* to do is decided by **RBAC**:
- a **Role** is a list of permissions — `verbs` (get/list/watch/create/…) on
  `resources` (pods, configmaps, …) within a namespace;
- a **RoleBinding** grants a Role to a **subject** (here, the ServiceAccount).

Authentication says *who you are*; authorization (RBAC) says *what you may do*.
The binding here is wired correctly — it grants the `pod-reader` Role to the
`pod-reader` ServiceAccount. The bug is **inside the Role**: it permits the right
verbs on the **wrong resource**. So listing pods is denied.

Ask the API directly, no pod required:
`kubectl -n katas auth can-i list pods --as=system:serviceaccount:katas:pod-reader`
→ prints `no` while broken, `yes` once fixed.
`kubectl -n katas describe role pod-reader` → which resources does it really cover?

## Role vs ClusterRole (interview-ready)
- **Role / RoleBinding** are namespaced (this kata).
- **ClusterRole / ClusterRoleBinding** are cluster-wide (nodes, namespaces, or a
  permission applied across every namespace).
- `roleRef` is **immutable** once a binding exists — to repoint a binding you
  delete and recreate it. (Here you only edit the Role's rules, which is fine.)

## The fix lives in
`katas/08-rbac/broken.yaml` — the `Role`'s `rules.resources`. Grant the verbs on
the resource the workload uses (`pods`), then `./kata check 8`.
