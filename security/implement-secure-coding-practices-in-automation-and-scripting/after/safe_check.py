import hashlib
from pathlib import Path
import subprocess  # nosec B404 - argument list used with shell=False


def run_check(target: str) -> int:
    if not target or "\x00" in target or target.startswith("-"):
        raise ValueError("invalid target path")
    path = Path(target)
    if not path.exists():
        raise FileNotFoundError(f"target does not exist: {target}")
    result = subprocess.run(["/bin/ls", "--", str(path)], shell=False, check=True)  # nosec B603
    return result.returncode


def digest(data: str) -> str:
    return hashlib.sha256(data.encode("utf-8")).hexdigest()
