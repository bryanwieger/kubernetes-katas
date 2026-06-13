# The missing setting

A Pod **greeter** is supposed to start, read a greeting from configuration, and
keep running. Instead it's stuck and never starts — status looks like
`CreateContainerConfigError`.

There's a ConfigMap named **greeter-config** that holds the real value. The Pod
tries to pull a value out of it into an environment variable named `GREETING`.

## What to notice
Config does not belong baked into an image — it's injected at runtime from a
ConfigMap (or Secret). When a container references a ConfigMap **key that does
not exist**, the kubelet can't assemble the container's environment, so it
refuses to start it: `CreateContainerConfigError`.

Compare what the Pod asks for against what the ConfigMap actually provides:
`kubectl -n katas get configmap greeter-config -o yaml`   → what keys exist?
`kubectl -n katas describe pod -l kata=03`                → which key did it fail on?

Your mission: get the Pod **Running** with `GREETING` populated from the ConfigMap.

## The fix lives in
`katas/03-config/broken.yaml` — in the container's `env: → valueFrom:
configMapKeyRef:` block. Edit, then `./kata check 3`.
