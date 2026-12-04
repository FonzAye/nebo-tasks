FROM python:3.11-slim

WORKDIR /sample-app

COPY requirements.txt requirements-server.txt ./
RUN pip install --no-cache-dir -r requirements.txt -r requirements-server.txt

COPY . .

RUN useradd --create-home --shell /bin/sh appuser && chown -R appuser:appuser /sample-app
USER appuser

EXPOSE 8000/tcp

CMD ["/bin/sh", "-c", "flask db upgrade && python seed.py && exec gunicorn app:app -b 0.0.0.0:8000"]
