# Task 23: DevOps development environment and tooling

Documents the local DevOps workstation setup (VS Code settings, recommended extensions, Python formatting/linting defaults, and CLI verification script).

## Files

- [.vscode/settings.json](.vscode/settings.json): LF endings, 2-space YAML/HCL/JSON, 4-space Python, format-on-save.
- [.vscode/extensions.json](.vscode/extensions.json): Python, Terraform, Docker, YAML, and ShellCheck extensions.
- [scripts/check_env.sh](scripts/check_env.sh): prints installed versions of required DevOps CLIs.

## Verify

```bash
./scripts/check_env.sh
```

## Outcome Artifacts checklist

- Workspace settings and extension recommendations: [.vscode/settings.json](.vscode/settings.json), [.vscode/extensions.json](.vscode/extensions.json)
- Verified installed toolchain output: [evidence/env-check.png](evidence/env-check.png)
- Short README documenting setup and verification: this file
