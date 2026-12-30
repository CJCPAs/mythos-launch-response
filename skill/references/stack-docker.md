# Docker/Container Hardening Reference

## Critical Checks

```bash
# Running as root?
docker ps -q | xargs -r docker inspect --format '{{.Name}}: user={{.Config.User}}'   # blank, 0 or root = root

# Image vulnerabilities
trivy image your-image:latest

# Docker daemon on network? (should return nothing)
ss -tlnp | grep -E ":237[56]"

# Docker socket mounted into containers?
docker ps -q | xargs -r docker inspect --format '{{.Name}}: {{range .Mounts}}{{.Source}} {{end}}' | grep docker.sock
```

## Hardening Actions

1. Run containers as non-root (USER directive in Dockerfile)
2. Drop all capabilities: `cap_drop: ALL`, add back only what's needed
3. Set `security_opt: no-new-privileges:true`
4. Use read-only filesystem: `read_only: true` with tmpfs for /tmp
5. Set resource limits (memory, CPU)
6. Use custom networks — no database ports mapped to host (published ports bypass UFW; bind to 127.0.0.1 if needed)
7. Internal network for databases: `internal: true`
8. Scan images in CI before push (Trivy, Grype, Docker Scout). Pin CI actions to full commit SHAs: `trivy-action` tags were hijacked on March 19, 2026 (CVE-2026-33634); avoid Trivy 0.69.4
9. Pin base image digests, not just tags
10. Multi-stage builds — keep build tools out of production images
11. No secrets in images (use secret managers, mount as files not env vars)
12. Do NOT set `DOCKER_CONTENT_TRUST=1`: Docker retired it and pulls of official images fail. Verify digests and Cosign/Notation signatures
13. Replace end-of-life bases: Node 20 ended April 30, 2026; use 24 or 26
14. Keep Docker Engine, runc and the **host kernel** current, and reboot (Copy Fail, CVE-2026-31431, is relevant to containers)

## Mythos Context
Mythos found a bug in a memory-safe VMM that let a guest crash the host, but could not build a working escape. Containers provide less isolation than VMs. Defense in depth: non-root + dropped capabilities + read-only + network isolation + scanned images.
