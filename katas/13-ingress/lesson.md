# Routed to nowhere

A Deployment **web** and its Service are healthy. In front of them an **Ingress**
publishes the app at `http://app.kata.test/`. But requests through the Ingress
come back **503 Service Temporarily Unavailable** — the page never loads, even
though the Pods are fine and the Service has Endpoints.

## Setup (real enforcement)
An Ingress is just data until an **ingress controller** acts on it. On minikube:

```
minikube addons enable ingress      # installs ingress-nginx (IngressClass "nginx")
```

`./kata check 13` curls the controller for you (with the right Host header), so
you don't need DNS or /etc/hosts.

## What to notice
An Ingress is an **L7 (HTTP) router**: it matches on **host** and **path** and
forwards to a **Service** + **port**. The controller watches Ingress objects and
configures itself accordingly. A 503 means the controller matched the rule but
couldn't get a healthy **upstream** — usually because the backend `service.port`
doesn't line up with the Service.

Here the rule forwards to port **8080**, but the Service `web` serves on **80**.

See it:
`kubectl -n katas describe ingress web`   → the host/path rule and backend port
`kubectl -n katas get svc web`            → the port the Service actually exposes

## Service vs Ingress (interview-ready)
- A **Service** (ClusterIP/NodePort/LoadBalancer) is L4 — it gives Pods a stable
  VIP and load-balances TCP/UDP.
- An **Ingress** is L7 HTTP routing in front of Services: host/path rules, TLS
  termination, one entry point fanning out to many Services. It needs a
  **controller** (nginx, Traefik, cloud LB) and an **IngressClass** to pick it.

## The fix lives in
`katas/13-ingress/broken.yaml` — the Ingress rule's `backend.service.port.number`.
Point it at the Service's real port (80), then `./kata check 13`.
