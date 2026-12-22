# Task 26: Secure coding in automation scripts (Bandit + ShellCheck)

Demonstrates hardening a Python helper and Bash script by comparing static scanner findings before and after remediation.

## Issues fixed

- **Python (`unsafe_check.py` -> `safe_check.py`):** replaced `subprocess.run(..., shell=True)` with an argument list (`shell=False`), replaced `md5` with `sha256`, and removed `yaml.load` without `SafeLoader` (`yaml.safe_load` / `json.loads`).
- **Bash (`unsafe_backup.sh` -> `safe_backup.sh`):** added `set -euo pipefail`, quoted all expansions to prevent word splitting, and validated the target directory before deleting temp files.

## Outcome Artifacts checklist

- Before (vulnerable) and after (hardened) scripts: [before/](before/), [after/](after/)
- Bandit and ShellCheck before/after scan output: [evidence/bandit-shellcheck.png](evidence/bandit-shellcheck.png)
- Short README documenting findings and fixes: this file
