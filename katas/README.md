# Kubernetes Katas 🥋

Fourteen small, broken clusters. You fix them one at a time. Each fix teaches one
orthogonal idea — and the checker validates against your **real, live cluster**,
not a simulation.

> Pairs with `../index.html` ("Think in Kubernetes"). Read a mental model there,
> then come here and *do* it.

## The dojo

| # | Title | What it teaches |
|---|-------|-----------------|
| 1 | It won't even start | Container images & the Pod lifecycle (`ImagePullBackOff`) |
| 2 | Nobody's home | Labels, selectors & Services (empty Endpoints) |
| 3 | The missing setting | ConfigMaps & env injection (`CreateContainerConfigError`) |
| 4 | Pending forever | Resource requests & the scheduler (`Insufficient memory`) |
| 5 | Running but unreachable | Readiness probes (`Running` ≠ `Ready`) |
| 6 | Won't bind | PersistentVolumeClaims & StorageClasses (`Pending` PVC) |
| 7 | The wrong key | Secrets & credential injection (a bad `secretKeyRef`) |
| 8 | Forbidden | ServiceAccounts & RBAC (`auth can-i`, Role/RoleBinding) |
| 9 | Picky about nodes | Node labels, `nodeSelector` & scheduling (no node matches) |
| 10 | An agent on every node | DaemonSets & node coverage (`DESIRED 0`) |
| 11 | Never finishes | Jobs, CronJobs & run-to-completion (never `Complete`) |
| 12 | No stable identity | StatefulSets & the headless Service (`clusterIP: None`) |
| 13 | Routed to nowhere | Ingress & L7 HTTP routing (a `503` backend mismatch) |
| 14 | The DNS trap | NetworkPolicy & egress control (forgetting to allow DNS) |

## Prerequisites

- A running cluster and `kubectl` pointed at it. Verify with **`./kata doctor`**.
- This was built against **minikube** (`minikube start`). Any cluster works, but
  a few katas need extra setup:
  - **kata 6** (storage) needs a default StorageClass — minikube ships `standard`.
  - **kata 8** (RBAC) runs a small `alpine/k8s` pod that calls the API.
  - **kata 13** (ingress) needs an ingress controller: `minikube addons enable ingress`.
  - **kata 14** (NetworkPolicy) is only *enforced* by a policy-aware CNI. To see
    traffic actually blocked, run a cluster with one: `minikube start --cni=calico`.

## The loop

```bash
./kata doctor        # confirm cluster + namespace are reachable
./kata list          # see them all and their status
./kata start 1       # briefing + deploy the broken manifest
#   ... investigate with kubectl, then edit katas/01-image/broken.yaml ...
./kata check 1       # re-applies your edit and validates; teaches on success
./kata hint 1        # nudge, if you're stuck
./kata solve 1       # reveal + apply the reference solution
```

Then `./kata start 2`, and so on. Everything lives in the **`katas`** namespace.

## Commands

| Command | Does |
|---------|------|
| `./kata list` | List katas + live status (not started / in progress / solved ✓) |
| `./kata start <n>` | Show the briefing and deploy the broken manifest |
| `./kata check <n>` | Re-apply your edits and validate the fix |
| `./kata hint <n>` | Print a targeted hint |
| `./kata solve <n>` | Apply the reference `solution.yaml` |
| `./kata reset [<n>]` | Tear down one kata, or `reset` alone wipes the whole namespace |
| `./kata cleanup` | End your session: delete the namespace **and** restore every puzzle |
| `./kata doctor` | Health-check the cluster, namespace, and StorageClasses |

## Testing the dojo

`./test-katas` self-tests every kata against the live cluster — for each it
asserts the broken manifest **fails** its check, the solution **passes**, and the
puzzle is restored. Pass numbers to test a subset:

```bash
./test-katas            # all of them
./test-katas 8 13 14    # just these
```

## How a kata is laid out

```
katas/0N-slug/
  lesson.md      # the briefing shown by `start`
  broken.yaml    # 🐛 the manifest you edit to fix
  solution.yaml  # ✅ the reference answer (revealed by `solve`)
  hint.txt       # the nudge shown by `hint`
  check.sh       # validates live cluster state; prints the lesson on success
  apply.sh       # (katas 6, 11, 12) custom apply for immutable resources
```

The bug is always marked with a `🐛` comment in `broken.yaml`. The point isn't
to find a needle — it's to connect the **symptom** (`kubectl get` / `describe`)
to the **cause** in the YAML, the way you will in a real incident.

When you're done: `./kata cleanup` to tear everything down and reset the puzzles.
