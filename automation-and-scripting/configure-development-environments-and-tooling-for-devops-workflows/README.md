# Task 23: DevOps development environment and tooling

Documents the local DevOps workstation setup (VS Code settings, recommended extensions, and CLI verification script).

## Files

- [.vscode/settings.json](.vscode/settings.json): LF endings, 2-space YAML/Terraform/JSON, 4-space Python with `black` formatter and basic type checking, format-on-save.
- [.vscode/extensions.json](.vscode/extensions.json): Python, Terraform, Docker, YAML, and ShellCheck extensions.
- [scripts/check_env.sh](scripts/check_env.sh): checks presence and prints resolved paths of required DevOps CLIs (including `bandit`).

## Python venv and verify

```bash
python3 -m venv .venv
source .venv/bin/activate
./scripts/check_env.sh
```

Note: `evidence/env-check.png` captures the CLI check output; debugger/IntelliSense UI screenshots are not included in this headless terminal lab.

## Outcome Artifacts checklist

- Workspace settings and extension recommendations: [.vscode/settings.json](.vscode/settings.json), [.vscode/extensions.json](.vscode/extensions.json)
- Verified installed toolchain output: [evidence/env-check.png](evidence/env-check.png)
- Short README documenting setup and verification: this file
