# Task 22: Container troubleshooting

Documents three reproduced Docker failure modes (tracked in GitHub issue `#73`), how each was diagnosed with `docker logs` and `docker inspect`, the fix applied, and verification output. Also includes a hardened Kubernetes Deployment manifest (`k8s/nginx-deployment.yaml`) applying the same read-only rootfs and `emptyDir` pattern from Case 3.

## Methodology

1. Reproduce the failure in an isolated container.
2. Inspect exit status, OOM flag, and stderr logs (`docker inspect`, `docker logs`, `docker stats`).
3. Apply the minimal fix (command path, memory limit, or writable `tmpfs`).
4. Re-run and verify clean exit or HTTP `200`.

## Case 1: Missing binary (`exit 127`)

```bash
docker run --name p6-22-c1 alpine:3.20 /bin/ngnix
docker inspect -f '{{.State.ExitCode}}' p6-22-c1   # 127
docker run --rm alpine:3.20 /bin/echo ok           # ok (exit 0)
```

Log excerpt: `exec: "/bin/ngnix": stat /bin/ngnix: no such file or directory`. See [evidence/cases-1-2.png](evidence/cases-1-2.png).

## Case 2: Out-of-memory kill (`exit 137`)

```bash
docker run --name p6-22-c2 --memory=32m --memory-swap=32m python:3.11-slim python -c 'b = bytearray(64*1024*1024)'
docker inspect -f 'exit_code={{.State.ExitCode}} oom_killed={{.State.OOMKilled}}' p6-22-c2
docker run --rm --memory=128m --memory-swap=128m python:3.11-slim python -c 'b = bytearray(64*1024*1024); print("ok: allocated 64 MiB")'
```

Root cause: `64 MiB` allocation exceeded the `32m` cgroup cap (`exit_code=137`, `oom_killed=true`). Fix: raise limit to `128m`. See [evidence/cases-1-2.png](evidence/cases-1-2.png).

## Case 3: Read-only root filesystem (`nginx`)

```bash
docker run --name p6-22-c3 --read-only nginx:1.27-alpine
docker logs p6-22-c3
docker run -d --name p6-22-c3-fix --read-only \
  --tmpfs /var/cache/nginx --tmpfs /var/run --tmpfs /tmp \
  -p 127.0.0.1:18081:80 nginx:1.27-alpine
curl -s -o /dev/null -w 'http_status=%{http_code}\n' http://127.0.0.1:18081/
```

Root cause: nginx cannot write runtime/cache files on a read-only rootfs. Fix: mount writable `tmpfs` paths (mirrored as `emptyDir` volumes in `k8s/nginx-deployment.yaml`). See [evidence/case-3-readonly.png](evidence/case-3-readonly.png).

## Preventive recommendations and lessons learned

- Validate image entrypoints/commands in CI smoke tests before deploy.
- Size container memory limits from real workload RSS and monitor OOM kills (`container_oom_events_total`).
- Run stateless containers with `readOnlyRootFilesystem: true` and mount explicit writable `tmpfs`/`emptyDir` paths.

## Outcome Artifacts checklist

- Reproduced failure and fix output (cases 1 and 2): [evidence/cases-1-2.png](evidence/cases-1-2.png)
- Reproduced read-only rootfs failure and fix output (case 3): [evidence/case-3-readonly.png](evidence/case-3-readonly.png)
- Hardened Kubernetes Deployment manifest: [k8s/nginx-deployment.yaml](k8s/nginx-deployment.yaml)
- Short README documenting problem, commands, root cause, fix, and verification: this file
