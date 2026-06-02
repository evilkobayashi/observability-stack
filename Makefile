.PHONY: install-stack port-forward-grafana port-forward-prometheus teardown status add-repos

add-repos:
	helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
	helm repo add grafana https://grafana.github.io/helm-charts
	helm repo update

install-stack: add-repos
	kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
	helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
		--namespace monitoring --values helm/prometheus/values.yaml --wait
	helm upgrade --install grafana grafana/grafana \
		--namespace monitoring \
		--values helm/grafana/values.yaml \
		--set-file "dashboards.default.flask-app.json=dashboards/api-dashboard.json" \
		--set-file "dashboards.default.cluster.json=dashboards/cluster-dashboard.json" \
		--wait
	helm upgrade --install loki grafana/loki \
		--namespace monitoring --values helm/loki/values.yaml --wait
	helm upgrade --install promtail grafana/promtail \
		--namespace monitoring \
		--set "config.lokiAddress=http://loki.monitoring.svc.cluster.local:3100/loki/api/v1/push" \
		--wait
	kubectl apply -f alerts/rules.yaml
	@echo "Stack installed. Run 'make port-forward-grafana' to access Grafana (admin/admin123)."

port-forward-grafana:
	@echo "Grafana: http://localhost:3000 (admin / admin123)"
	kubectl port-forward -n monitoring svc/grafana 3000:80

port-forward-prometheus:
	@echo "Prometheus: http://localhost:9090"
	kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090

status:
	@echo "=== Monitoring Pods ==="
	kubectl get pods -n monitoring
	@echo "=== Alert Rules ==="
	kubectl get prometheusrule -n monitoring

teardown:
	helm uninstall promtail -n monitoring || true
	helm uninstall loki -n monitoring || true
	helm uninstall grafana -n monitoring || true
	helm uninstall prometheus -n monitoring || true
	kubectl delete namespace monitoring || true
