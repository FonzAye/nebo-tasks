# menu-api

Vendored from [`edonosotti/ci-cd-tutorial-sample-app`](https://github.com/edonosotti/ci-cd-tutorial-sample-app) at commit `550f5f19a8492bdf0adac653c7cce2dc5d74428d` (forked at [`FonzAye/ci-cd-tutorial-sample-app`](https://github.com/FonzAye/ci-cd-tutorial-sample-app)).

The 2020 upstream dependencies (`Flask==1.1.2`, `ubuntu:18.04`) no longer resolve on modern Python, so dependencies are pinned to Flask 3.1 on `python:3.11-slim`, `seed.py` and `tests/test_routes.py` push an explicit `app_context()`, and container startup runs `flask db upgrade && python seed.py` before `gunicorn`.

## Run and test

```bash
pip install -r apps/menu-api/requirements.txt
(cd apps/menu-api && python -m unittest discover -s tests -v)
docker build -t menu-api:local apps/menu-api
docker run --rm -d --name menu-api-test -p 8000:8000 menu-api:local
curl -s http://localhost:8000/
curl -s http://localhost:8000/menu
docker stop menu-api-test
```
