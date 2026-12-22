# Task 22: Container troubleshooting

Documents three reproduced Docker failure modes, how each was diagnosed with `docker logs` and `docker inspect`, the fix applied, and verification output. Also includes a hardened Kubernetes Deployment manifest (`k8s/nginx-deployment.yaml`).

## Case 1: Missing binary (`exit 127`)

Starting `alpine:3.20` with `/bin/ngnix` fails immediately and exits with status `127` (`executable file not found in $PATH`). Inspecting the exit code with `docker inspect -f '{{.State.ExitCode}}' p6-22-c1` confirms the runtime could not locate the binary. Fixing the command path lets the container start and exit `0`. See [evidence/cases-1-2.png](evidence/cases-1-2.png).

## Case 2: Out-of-memory kill (`exit 137`)

A `python:3.11-slim` container capped at `32m` RAM/swap allocates `64 MiB` and is killed by the kernel OOM killer. Running `docker inspect -f 'exit_code={{.State.ExitCode}} oom_killed={{.State.OOMKilled}}' p6-22-c2` confirms `exit_code=137` and `oom_killed=true`. Raising the memory limit to `128m` resolves the crash and prints `ok: allocated 64 MiB`. See [evidence/cases-1-2.png](evidence/cases-1-2.png).

## Case 3: Read-only root filesystem (`nginx`)

Running `nginx:1.27-alpine` with `--read-only` exits because nginx cannot write runtime files under `/var/cache/nginx` or `/var/run`. Mounting writable `tmpfs` directories for `/var/cache/nginx`, `/var/run`, and `/tmp` keeps the root filesystem read-only while nginx serves `http_status=200`. See [evidence/case-3-readonly.png](evidence/case-3-readonly.png).

## Outcome Artifacts checklist

- Reproduced failure and fix output (cases 1 and 2): [evidence/cases-1-2.png](evidence/cases-1-2.png)
- Reproduced read-only rootfs failure and fix output (case 3): [evidence/case-3-readonly.png](evidence/case-3-readonly.png)
- Hardened Kubernetes Deployment manifest: [k8s/nginx-deployment.yaml](k8s/nginx-deployment.yaml)
- Short README documenting problem, commands, root cause, fix, and verification: this file
