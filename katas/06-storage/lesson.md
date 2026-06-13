# Won't bind

A Deployment **vault** needs a piece of persistent disk to store data that must
survive Pod restarts. It declares a PersistentVolumeClaim named **vault-data**
and mounts it. But the Pod is stuck `Pending`, and the claim is stuck too:
`kubectl -n katas get pvc` shows STATUS `Pending`.

## What to notice
Persistent storage is a three-part idea:
- a **PersistentVolume (PV)** is the actual disk,
- a **PersistentVolumeClaim (PVC)** is your request to claim some,
- a **StorageClass** is the template that auto-provisions a PV on demand.

When a PVC names a StorageClass that **doesn't exist** (or has no provisioner),
nothing can fulfill the claim. The PVC hangs in `Pending`, and any Pod that
mounts it can't start either — it waits for storage that never arrives.

See what's available vs. what was asked for:
`kubectl get storageclass`                       → which classes really exist?
`kubectl -n katas describe pvc vault-data`        → Events: "storageclass ... not found"

Your mission: get the PVC **Bound** and the Pod **Running**.

## Note
A PVC's `storageClassName` is immutable once created, so `./kata check 6`
recreates the claim for you when you re-check. Just edit and re-check as usual.

## The fix lives in
`katas/06-storage/broken.yaml` — under the PVC's `storageClassName`. Use a class
that exists (on minikube that's `standard`). Edit, then `./kata check 6`.
