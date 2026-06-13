# Nobody's home

A Deployment **api** is running fine — its Pods are healthy. In front of it
sits a Service, also named **api**, meant to load-balance traffic to those Pods.

But the Service routes to nothing. Curl it and you get connection refused /
no response. No error appears anywhere. The Pods are up. The Service exists.
And yet... silence.

## What to notice
A Service doesn't know about Pods by name or IP. It finds them by **label**,
using its `selector`. The set of matching Pod IPs is the Service's **Endpoints**.

If the selector matches no Pods, the Endpoints list is empty — and traffic
goes into a void, with no complaint. This is the single most common Service bug.

Check it directly:
`kubectl -n katas get endpoints api`     → is it `<none>`?
`kubectl -n katas get pods --show-labels` → what labels do the Pods actually have?

Your mission: make the Service's Endpoints list at least one Pod IP.

## The fix lives in
`katas/02-service/broken.yaml` — compare the Service's `selector` against the
Pods' `labels`. Edit, then `./kata check 2`.
