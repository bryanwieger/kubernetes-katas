# It won't even start

A Deployment named **hello-web** wants 2 replicas of an nginx web server.
But the Pods never come up. They sit there, unhappy.

Your mission: get **both replicas Running and Ready**.

## What to notice
A Pod that can't even pull its image never reaches `Running`. The cluster will
tell you exactly why — if you ask it. Climb the debugging ladder:

`kubectl -n katas get pods`  →  look at the STATUS column.
`kubectl -n katas describe pod -l kata=01`  →  read the **Events** at the bottom.

The Events section is where Kubernetes confesses. The phrase you find there
names your bug precisely.

## The fix lives in
`katas/01-image/broken.yaml` — under the container's `image:` field.
Edit it, then run `./kata check 1`.
