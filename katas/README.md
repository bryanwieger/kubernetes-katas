# Kubernetes Katas 🥋

Six small, broken clusters. You fix them one at a time. Each fix teaches one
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

## Prerequisites

- A running cluster and `kubectl` pointed at it. Verify with **`./kata doctor`**.
- This was built against **minikube** (`minikube start`). Any cluster works;
  kata 6 just needs a default StorageClass (minikube ships `standard`).

## The loop

```bash
./kata doctor        # confirm cluster + namespace are reachable
./kata list          # see all six and their status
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
| `./kata doctor` | Health-check the cluster, namespace, and StorageClasses |

## How a kata is laid out

```
katas/0N-slug/
  lesson.md      # the briefing shown by `start`
  broken.yaml    # 🐛 the manifest you edit to fix
  solution.yaml  # ✅ the reference answer (revealed by `solve`)
  hint.txt       # the nudge shown by `hint`
  check.sh       # validates live cluster state; prints the lesson on success
  apply.sh       # (kata 6 only) custom apply for immutable resources
```

The bug is always marked with a `🐛` comment in `broken.yaml`. The point isn't
to find a needle — it's to connect the **symptom** (`kubectl get` / `describe`)
to the **cause** in the YAML, the way you will in a real incident.

When you're done: `./kata reset` to clean up.
