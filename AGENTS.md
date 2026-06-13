# AGENTS.md

Guidance for AI agents (and humans) working in this repo. Keep it accurate when you change things.

## What this is

A Kubernetes **learning** project — not a deployable app:

- `index.html` — a self-contained interactive guide (vanilla JS, no deps, no build). Flashcards live in the `CARDS` array and the quiz in the `QUIZ` array near the bottom of the file; add objects there to extend either. Open with `npx lavish-axi index.html` or directly in a browser.
- `katas/` — a Bash trainer that deploys broken manifests to a **live cluster** (namespace `katas`) and validates fixes. This is where most work happens.

## How the katas work

The `katas/kata` CLI is the entry point. Lifecycle for kata `N`:

- **`start N`** → snapshots `broken.yaml` to `.orig.yaml` (once), then applies it.
- **`check N`** → re-applies `broken.yaml`, then runs the kata's `check.sh` against the live cluster.
- **`solve N`** → copies `solution.yaml` over `broken.yaml` and applies it (the fix becomes visible in the file the loop edits).
- **`reset N`** → deletes the kata's resources and restores `broken.yaml` from `.orig.yaml`; `reset` (no arg) deletes the whole `katas` namespace.
- **`cleanup`** → end-of-session teardown: deletes the `katas` namespace **and** restores every kata's `broken.yaml` from its `.orig.yaml` (then drops the snapshot), leaving the dojo pristine. Cluster add-ons (e.g. the ingress addon) are left untouched.

Everything is keyed off two conventions, so **every resource in a kata must**:
1. live in `namespace: katas`, and
2. carry the label `kata: "NN"` (a **string**, e.g. `"03"`) on the top-level object *and* (for Deployments) the pod template.

`list` uses `kubectl get ... -l kata=NN` to detect "started", and runs each `check.sh` with `QUIET=1 CHECK_TIMEOUT=0` to mark "solved ✓".

### The `check.sh` contract

Each `check.sh` sources `katas/_lib.sh` and must:
- exit `0` when solved, non-zero otherwise;
- when `QUIET` is set, print **nothing** (status probe) — just exit with the right code;
- otherwise print the lesson on success / a targeted hint on failure;
- wrap its cluster polling in `retry <seconds> <fn>` (which `CHECK_TIMEOUT` overrides; `0` = check once).

Helpers from `_lib.sh`: `kj <res> <jsonpath>` (kubectl get in the `katas` ns), `retry`, and `pass`/`fail`/`info`/`hint` printers.

### Optional `apply.sh`

If a kata uses **immutable** fields (e.g. a PVC's `storageClassName`, a Service's `clusterIP`, a Job's pod template), add an `apply.sh` in the kata folder. The CLI runs it instead of a plain `kubectl apply` and it must delete+recreate the affected objects from `broken.yaml`. See `katas/06-storage/apply.sh` (PVC), `katas/11-job/apply.sh` (Job), and `katas/12-statefulset/apply.sh` (headless Service).

## Adding a kata

1. Create `katas/NN-slug/` and write:
   - `broken.yaml` — the bug, marked with a `🐛` comment. Label everything `kata: "NN"`, namespace `katas`. **Prefer Deployments** so a re-`apply` rolls cleanly (no manual delete).
   - `solution.yaml` — identical but fixed (mark the fix with `✅`).
   - `lesson.md` — the briefing shown by `start` (what's broken, what to notice, what to edit).
   - `hint.txt` — a few lines pointing at the right `kubectl` command and the fix.
   - `check.sh` — follow the contract above (start from the skeleton below).
2. Register it in the `KATAS` array in `katas/kata`: `"NN-slug|Short Title|Theme"`.
3. Add an `apply.sh` only if the kata touches immutable resources.
4. Test the full loop: `./kata start NN && ./kata solve NN && ./kata check NN` (expect pass), then `./kata reset NN` (restores the bug). Verify `./kata list` shows it. Or just run **`./test-katas NN`**, which asserts broken-fails + solved-passes + restored for you (no args = every kata).
5. If the kata introduces a new resource **kind** that isn't covered by `kubectl get all` (ServiceAccount/Role/RoleBinding/NetworkPolicy/Ingress/…), add it to the delete list in `cmd_reset` so `reset` doesn't leak it.

Keep katas **orthogonal** — each should teach one distinct idea. The fourteen cover: images, services/labels, config, scheduling, probes, storage, Secrets, RBAC/ServiceAccounts, node selection, DaemonSets, Jobs/CronJobs, StatefulSets, Ingress, and NetworkPolicy (egress).

### `check.sh` skeleton

```bash
#!/usr/bin/env bash
source "$(dirname "$0")/../_lib.sh"

solved() { [ "$(kj deploy/NAME '{.status.readyReplicas}')" = "1" ]; }

if retry 30 solved; then
  [ -n "${QUIET:-}" ] && exit 0
  pass "..."
  info "What you just learned:"
  echo "   • ..."
  exit 0
else
  [ -n "${QUIET:-}" ] && exit 1
  fail "..."
  hint "Try: kubectl -n $NS describe pod -l kata=NN"
  exit 1
fi
```

Then `chmod +x katas/NN-slug/check.sh` (and `apply.sh` if present).

## Conventions & gotchas

- Label values are **strings**: `kata: "03"`, not `kata: 03`.
- Validate before committing: `bash -n` every script and `kubectl apply --dry-run=client -f` every manifest.
- A failed interactive `check` waits up to its retry timeout (capped at 30s by the CLI) — keep `retry` windows modest so wrong answers fail fast.
- `.orig.yaml` files are gitignored runtime state; never commit them.
- Requires `kubectl` + a writable cluster (built against **minikube**). Cluster-setup-dependent katas: **6** needs a default StorageClass (minikube's `standard`); **13** needs an ingress controller (`minikube addons enable ingress`) and reaches it via `kubectl port-forward` so it works on any OS/driver; **14** is only *enforced* by a policy-aware CNI (`minikube start --cni=calico`) — without one its check still gates on the policy being authored correctly.
- Images must be **multi-arch** (the dev cluster is arm64). `nginx:1.27-alpine`, `busybox:1.36`, and `alpine/k8s` work; `rancher/kubectl` is shell-less (no `sh`), so use `alpine/k8s` when a kata needs `kubectl` in a pod.
