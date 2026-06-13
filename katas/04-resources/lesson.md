# Pending forever

A Deployment **cruncher** asks for a single Pod. The image is fine, the config
is fine — but the Pod just sits in `Pending` and never gets scheduled onto a node.

## What to notice
Before a Pod can run, the **scheduler** must find a node with enough free
capacity to satisfy the Pod's resource **requests**. A request is a reservation:
"I need at least this much CPU/memory." If no node can satisfy it, the Pod stays
`Pending` indefinitely — there's nothing wrong with the container itself.

This Pod requests an absurd amount of memory that no node in your cluster has.

Read the scheduler's verdict:
`kubectl -n katas get pods`                  → STATUS is Pending
`kubectl -n katas describe pod -l kata=04`   → Events: "0/N nodes are available:
                                                Insufficient memory"

Your mission: right-size the request so the Pod schedules and runs.

## Requests vs limits (keep them straight)
- **request** = what the scheduler reserves to place the Pod.
- **limit**   = the hard ceiling the kernel enforces while it runs.

## The fix lives in
`katas/04-resources/broken.yaml` — under `resources.requests.memory`.
Edit it to something a node can actually provide (e.g. `64Mi`), then `./kata check 4`.
