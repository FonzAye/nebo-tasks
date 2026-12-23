# Task 21: Container observability (Prometheus + Grafana + cAdvisor)

Runs a local Docker Compose monitoring stack with Prometheus, Grafana (file-provisioned datasource and dashboard), and cAdvisor scraping real container CPU and memory metrics.

## Build, run, and verify

```bash
export GRAFANA_ADMIN_PASSWORD='replace-with-local-password'
docker compose up -d
curl -sf http://localhost:9090/api/v1/targets | python3 -m json.tool
curl -sf 'http://localhost:9090/api/v1/query?query=count(container_memory_usage_bytes)'
curl -sf http://localhost:3001/api/health
```

Lab scope note: this stack focuses on container metrics via Prometheus + cAdvisor + Grafana (CPU and memory dashboard panels; no network/disk panels, Loki log aggregation, or Alertmanager rules). `docker-compose.yml` requires `GRAFANA_ADMIN_PASSWORD` with no weak default fallback.

## Cleanup

```bash
docker compose down -v
```

## Outcome Artifacts checklist

- Compose stack and monitoring config: [docker-compose.yml](docker-compose.yml), [prometheus/prometheus.yml](prometheus/prometheus.yml)
- Provisioned Grafana datasource and dashboard: [grafana/provisioning/datasources/prometheus.yml](grafana/provisioning/datasources/prometheus.yml), [grafana/provisioning/dashboards/containers.json](grafana/provisioning/dashboards/containers.json)
- Running containers and healthy scrape targets: [evidence/stack-and-targets.png](evidence/stack-and-targets.png)
- Provisioned Grafana dashboard and live container metric query: [evidence/grafana-metrics.png](evidence/grafana-metrics.png)
- Short README documenting stack layout, scrape targets, and commands: this file
