# The DNS trap

Two workloads in `katas`: a **web** Service and a **client** Pod. A
**NetworkPolicy** named `client-egress` governs what the client may reach, and it
*does* include a rule allowing traffic to `web` on port 80. Yet from inside the
client, `wget http://web` fails — and it fails at **name resolution**, before any
connection to web is even attempted.

## Setup (real enforcement)
NetworkPolicies are **only enforced by a CNI that implements them**. minikube's
default CNI does **not**. To actually see traffic blocked and allowed, run a
cluster with a policy-enforcing CNI:

```
minikube start --cni=calico        # (a fresh cluster; Calico enforces NetworkPolicy)
```

`./kata check 14` verifies two things: that the policy permits DNS, and that the
client can really reach `web`.

## What to notice
A NetworkPolicy is **default-allow until something selects a Pod** — then, for
the selected direction, it flips to **default-deny** and only the listed rules
are permitted. This policy sets `policyTypes: [Egress]` on the client, so **all**
of the client's outbound traffic is denied except what's explicitly allowed.

The rule allows TCP 80 to `web` — but to connect to `web` the client must first
**resolve the name**, and DNS (CoreDNS, in `kube-system`, on **port 53**) isn't
in the allow-list. So the lookup is dropped and `wget` never gets an IP. This is
the single most common NetworkPolicy mistake: locking down egress and forgetting
DNS.

See it (with enforcement on):
`kubectl -n katas exec deploy/client -- nslookup web`   → fails / times out
`kubectl -n katas exec deploy/client -- wget -T3 -qO- http://web` → "bad address"

## NetworkPolicy mental model (interview-ready)
- Selecting a Pod for a direction = default-deny that direction for it; rules are
  the allow-list (there's no "deny" rule — you allow what's needed).
- **Egress** controls outbound, **Ingress** inbound; a `{}` empty policy that
  selects all Pods with no rules is a namespace-wide default-deny.
- Almost every egress policy needs an explicit **DNS allow** (UDP+TCP 53 to
  kube-system), or nothing resolves.

## The fix lives in
`katas/14-netpol/broken.yaml` — add an `egress` rule that allows DNS (UDP and TCP
port 53) to the `kube-system` namespace, then `./kata check 14`.
