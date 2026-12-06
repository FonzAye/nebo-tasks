# Task 5: Artifact versioning and rollback

Automated semantic versioning for `ghcr.io/fonzaye/menu-api` using [semantic-release](../../.releaserc.json) in [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), with versioned Prod deployments and rollbacks via [p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml).

## Versioning and rollback

- Conventional Commits on `main` (`feat:` / `fix:`) trigger `cycjimmy/semantic-release-action@v4` (`v${version}` Git tags and GitHub Releases; no `@semantic-release/git` commit push to protected `main`).
- Unversioned commits (`docs:`, `chore:`) still build `sha-<short>` and deploy Dev by digest; when a new release is published, `docker buildx imagetools create` aliases that digest to `X.Y.Z` without rebuilding. ECR (added in Task 8) enforces immutable tags and the 50-image retention policy, while GHCR acts as the build/publish mirror.
- Rollback dispatches `p2-04-deploy-prod.yml` with an older immutable `X.Y.Z` tag (`gh workflow run p2-04-deploy-prod.yml -f version=1.0.0`) after `environment: prod` approval.

## Outcome Artifacts checklist

- CI/CD configuration showing versioning implementation: [.releaserc.json](../../.releaserc.json), [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml), [evidence/versioning-config.png](evidence/versioning-config.png)
- Container registry screenshots showing multiple tagged versions: [evidence/ghcr-versions.png](evidence/ghcr-versions.png)
- Pipeline execution logs displaying version generation: [evidence/release-logs.png](evidence/release-logs.png)
- Screenshots of release pipeline deploying specific version: [evidence/prod-deploy-1.1.0.png](evidence/prod-deploy-1.1.0.png)
- Demonstration of successful rollback to previous version: [evidence/rollback-1.0.0.png](evidence/rollback-1.0.0.png), [evidence/rollback-inspect.png](evidence/rollback-inspect.png)
- Git repository with versioning configuration and tags: [evidence/git-tags-releases.png](evidence/git-tags-releases.png)
- Documentation of versioning strategy and scheme used: this file
- Short README documenting versioning approach, version generation, deployment by version, and rollback procedure: this file

Previous: [Task 4](../configure-continuous-integration-and-deployment-delivery-flows-from-scratch/) · Next: [Task 6](../integrate-feedback-loop-into-continuous-integration-and-deployment/)
