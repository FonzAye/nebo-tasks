import hashlib
import subprocess


def run_check(target):
    return subprocess.run(f"ls {target}", shell=True, check=False).returncode


def digest(data):
    return hashlib.md5(data.encode()).hexdigest()
