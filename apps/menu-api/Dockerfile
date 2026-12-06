FROM python:3.11-slim

WORKDIR /sample-app
ENV FLASK_APP=app

COPY requirements.txt requirements-server.txt ./
RUN pip install --no-cache-dir -r requirements.txt -r requirements-server.txt

COPY . .

RUN useradd --create-home --shell /bin/sh appuser && chown -R appuser:appuser /sample-app
USER appuser

EXPOSE 8000/tcp

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/')" || exit 1

CMD ["/bin/sh", "-c", "flask db upgrade && python seed.py && exec gunicorn app:app -b 0.0.0.0:8000"]
