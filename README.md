<h1 align="center">🧠 Think in Kubernetes &nbsp;·&nbsp; 🥋 Kubernetes Katas</h1>

<p align="center">
  <i>Learn to <b>think</b> in Kubernetes — then prove it by fixing six broken clusters with your own hands.</i>
</p>

<p align="center">
  <img src="media/guide-hero.png" width="760" alt="Think in Kubernetes — interactive guide" />
</p>

<p align="center">
  <code>kubectl</code> stops feeling like magic once you hold the right mental models. This repo gives you both halves of that:
  an <b>interactive guide</b> for the theory, and a <b>hands-on kata trainer</b> that runs against a real cluster.
</p>

---

## Two ways to learn

| | What it is | How you use it |
|---|---|---|
| 📖 **The Guide** (`index.html`) | A self-contained interactive page: 8 mental models, a flashcard deck, and a scored quiz. No build step, no dependencies. | `npx lavish-axi index.html` (or just open the file) |
| 🥋 **The Katas** (`katas/`) | Six deliberately-broken manifests you fix one at a time. Each `check` validates your fix against a **live cluster** and teaches the lesson. | `cd katas && ./kata start 1` |

---

## 📖 The Guide

Theory that sticks, because it leads with *how to see* — declarative reconciliation, `spec` vs `status`, Pods as cattle,
the controller stack, labels as glue, and the universal debugging ladder. Then it makes you recall it.

<table>
  <tr>
    <td width="50%"><img src="media/guide-model.png" alt="Mental-model section with diagrams" /></td>
    <td width="50%"><img src="media/guide-quiz.png" alt="Quiz with instant right/wrong feedback" /></td>
  </tr>
  <tr>
    <td align="center"><sub><b>Mental models</b> with diagrams &amp; analogies</sub></td>
    <td align="center"><sub><b>12-question quiz</b> with instant explanations</sub></td>
  </tr>
</table>

**🃏 Active-recall flashcards** — 27 cards, filterable by topic, flip with a click or <kbd>Space</kbd>:

<p align="center">
  <img src="media/flashcards-demo.gif" width="720" alt="Flashcard deck flipping" />
</p>

```bash
npx lavish-axi index.html     # serve it for review/annotation
# ...or just double-click index.html — it's a single portable file
```

---

## 🥋 The Katas

Each kata drops a broken Deployment (and friends) into the `katas` namespace. You read the symptom with `kubectl`,
fix the `🐛` in `broken.yaml`, and re-check. The checker inspects the **real cluster state** — not a simulation —
and prints what you just learned the moment it passes.

<p align="center">
  <img src="media/kata-demo.gif" width="820" alt="Solving kata 1 end to end" />
</p>

### The dojo — six orthogonal failure modes

| # | Title | Teaches | The bug → symptom |
|---|-------|---------|-------------------|
| 1 | It won't even start | Images & the Pod lifecycle | bad image tag → `ImagePullBackOff` |
| 2 | Nobody's home | Labels, selectors & Services | selector mismatch → empty Endpoints |
| 3 | The missing setting | ConfigMaps & env injection | missing key → `CreateContainerConfigError` |
| 4 | Pending forever | Resource requests & scheduling | 512Gi request → `Pending` |
| 5 | Running but unreachable | Readiness probes | wrong probe port → `Running` but never `Ready` |
| 6 | Won't bind | PersistentVolumeClaims & StorageClasses | bogus class → `Pending` PVC |

### Quickstart

```bash
# Prereqs: a running cluster + kubectl. Built against minikube:
minikube start

cd katas
./kata doctor      # verify cluster, namespace, and StorageClass
./kata list        # see all six + live status (not started / in progress / solved ✓)

./kata start 1     # briefing + deploy the broken manifest
#   ...investigate with kubectl, then edit katas/01-image/broken.yaml...
./kata check 1     # re-applies your fix, validates, and teaches on success
```

### Every command

| Command | Does |
|---------|------|
| `./kata list` | List katas + live status |
| `./kata start <n>` | Show the briefing and deploy the broken manifest |
| `./kata check <n>` | Re-apply your edits and validate the fix |
| `./kata hint <n>` | Print a targeted hint |
| `./kata solve <n>` | Reveal + apply the reference solution |
| `./kata reset [<n>]` | Restore one puzzle (or wipe the whole namespace) |
| `./kata doctor` | Health-check cluster, namespace, and StorageClasses |

> Stuck? `./kata hint <n>`. Want the answer? `./kata solve <n>` writes the fix into `broken.yaml`;
> `./kata reset <n>` restores the original puzzle so katas are infinitely replayable.

---

## How it's built

- **Guide** — one dependency-free `index.html` (vanilla JS, ~43 KB). Flashcards and the quiz are plain objects rendered at runtime; progress lives in the DOM. Portable enough to open from disk.
- **Katas** — pure Bash + `kubectl`. Each kata is a folder (`broken.yaml`, `solution.yaml`, `lesson.md`, `hint.txt`, `check.sh`). The `check.sh` scripts poll live cluster state via `kubectl ... -o jsonpath`, so a "pass" means the cluster genuinely reached the desired state.

```
.
├── index.html              # the interactive guide
├── katas/
│   ├── kata                # the trainer CLI
│   ├── _lib.sh             # shared helpers
│   └── 0N-topic/           # one folder per kata
└── media/                  # screenshots & gifs
```

## Requirements

- `kubectl` and a cluster you can write to (**minikube** recommended — kata 6 just needs a default StorageClass, which minikube provides as `standard`).
- `bash`. That's it. The guide needs nothing but a browser.

---

<p align="center"><sub>Built as a learning project. Read the theory, then go break things on purpose. 🥋</sub></p>
