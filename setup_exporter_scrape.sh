#!/bin/bash
# Wire Holmes toolset exporter into Prometheus scrape config
HOST_IP=$(ifconfig en0 2>/dev/null | grep 'inet ' | awk '{print $2}')
echo "Host IP: $HOST_IP"

# 1. Create Service + Endpoints
kubectl -n monitoring apply -f - <<YAML
apiVersion: v1
kind: Service
metadata:
  name: holmes-exporter
  namespace: monitoring
  labels:
    app: holmes-exporter
spec:
  ports:
    - name: metrics
      port: 9999
      targetPort: 9999
---
apiVersion: v1
kind: Endpoints
metadata:
  name: holmes-exporter
  namespace: monitoring
  labels:
    app: holmes-exporter
subsets:
  - addresses:
      - ip: ${HOST_IP}
    ports:
      - name: metrics
        port: 9999
YAML

# 2. Create ServiceMonitor
kubectl -n monitoring apply -f - <<YAML
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: holmes-exporter
  namespace: monitoring
  labels:
    release: kps
spec:
  selector:
    matchLabels:
      app: holmes-exporter
  endpoints:
    - port: metrics
      interval: 30s
YAML

echo "Done. Check Prometheus targets in 30s."
