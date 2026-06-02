# observability-stack

**EN:** Full observability stack deployed on Kubernetes via Helm. Monitors the Flask API from [k8s-homelab](https://github.com/evilkobayashi/k8s-homelab) and the cluster itself. Dashboards are provisioned as code (no manual clicks). Alerts fire on CPU saturation, pod crash-loops, and app downtime.

**PT:** Stack completo de observabilidade deployado no Kubernetes via Helm. Monitora a API Flask do [k8s-homelab](https://github.com/evilkobayashi/k8s-homelab) e o cluster. Dashboards provisionados como código (sem cliques manuais). Alertas disparam em saturação de CPU, crash-loops de pods e downtime da app.

## Stack

| Component | Purpose |
|-----------|---------|
| Prometheus | Metrics collection and alerting engine |
| Grafana | Dashboard visualization and log exploration |
| Loki | Log aggregation |
| Promtail | Log shipping from pods to Loki |
| Alertmanager | Alert routing (configurable webhooks) |

## Architecture / Arquitetura

```
Flask App pods ──metrics──► Prometheus ──► Alertmanager ──► webhook
     │                           │
     │                           ▼
     └──logs──► Promtail ──► Loki ──► Grafana dashboards
                                           ▲
                                   Prometheus datasource
```

## Prerequisites / Pré-requisitos

- Minikube running with Flask app deployed (see [k8s-homelab](https://github.com/evilkobayashi/k8s-homelab))
- Helm >= 3.14
- kubectl

## How to run / Como executar

```bash
# Install full observability stack
make install-stack

# Access Grafana (admin / admin123)
make port-forward-grafana
# Open: http://localhost:3000

# Access Prometheus
make port-forward-prometheus
# Open: http://localhost:9090

# Check status
make status

# Remove everything
make teardown
```

## Dashboards / Painéis

| Dashboard | Metrics shown |
|-----------|--------------|
| Flask App | App up/down status, HTTP requests/s |
| Cluster Overview | CPU %, Memory %, Pod count by namespace |

## Alert Rules / Regras de Alerta

| Alert | Condition | Severity |
|-------|-----------|----------|
| FlaskAppDown | App unreachable for > 1 min | critical |
| HighCPUUsage | CPU > 80% for 2 min | warning |
| PodCrashLooping | Pod restarting frequently | critical |

## Dashboard Provisioning / Provisionamento de Dashboards

Dashboards are loaded from `dashboards/*.json` at deploy time via `--set-file` Helm flags — no manual Grafana UI interaction required. This follows the GitOps principle: dashboard state is version-controlled and reproducible.

## What you'll learn / O que você aprende

- Prometheus operator and scrape configuration
- Grafana dashboard provisioning as code (GitOps approach)
- Loki log aggregation with Promtail
- PrometheusRule CRDs for declarative alert management
- Full observability stack orchestration via Helm
