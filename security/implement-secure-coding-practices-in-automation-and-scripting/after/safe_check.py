import hashlib
import subprocess  # nosec B404 - argument list used with shell=False


def run_check(target: str) -> int:
    return subprocess.run(["/bin/ls", target], shell=False, check=False).returncode  # nosec B603


def digest(data: str) -> str:
    return hashlib.sha256(data.encode("utf-8")).hexdigest()
