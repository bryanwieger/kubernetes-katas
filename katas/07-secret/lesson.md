# The wrong key

A Deployment **app** reads its database credentials from a Secret named
**db-credentials** — a username and a password, injected as environment
variables. The Secret exists and holds both values. Yet the Pod never reaches
`Ready`: `kubectl -n katas get pods` shows `CreateContainerConfigError`.

## What to notice
A `secretKeyRef` (like a `configMapKeyRef`) names **two** things: the Secret and
a **key inside it**. If the key doesn't exist and the reference isn't marked
`optional: true`, the kubelet can't assemble the container's environment — so it
refuses to start the container at all. The image is fine; the wiring is wrong.

This is the Secret twin of kata 03's ConfigMap bug, with one twist: Secret
values are **base64-encoded** at rest, so you read the *keys* (not the plaintext)
to see what's actually available.

See what the Secret really contains:
`kubectl -n katas get secret db-credentials -o jsonpath='{.data}'` → the key names
`kubectl -n katas describe pod -l kata=07` → Events: `couldn't find key db-password`

## ConfigMap vs Secret (interview-ready)
- Same injection mechanics (`env.valueFrom`, or mount as a volume).
- A **Secret** is base64-encoded and handled more carefully (not printed in
  describe, can be encrypted at rest, RBAC-restricted) — but base64 is **not**
  encryption. Use Secrets for credentials/keys, ConfigMaps for plain config.

## The fix lives in
`katas/07-secret/broken.yaml` — the `DB_PASS` env var's `secretKeyRef.key`.
Point it at a key the Secret actually defines, then `./kata check 7`.
