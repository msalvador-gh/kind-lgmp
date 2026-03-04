# KinD with LGMP: Loki Grafana Mimir Prometheus Promtail
This repository allows for the quick deployment of a local disposable lab environment with KinD kubernetes monitored by a Grafana LGMP stack (Loki, Mimir, Prometheus) (plus Promtail).

It comes with bash scripts & deployment files for KinD and docker-compose deployment files for LGMP.

#### Useful for:
Developing, testing, learning:
- Kubernetes:
  - Quick deployment & testing of apps from local dev or public
- Grafana monitoring:
  - Monitoring of k8s and apps with the full stack:
    - Dashboards
    - Metrics
    - Logs
    - Alerts

### Required tools:
- Docker Desktop   # docker engine
- KinD  # kubernetes in docker
- kubectl   # to manage kind
- Originally deployed in MacOS

## Architecture

### Kind cluster:
|Node|Role|
|---|---|
|lab-control-plane|Single control-plane|
|lab-worker|Worker|
|lab-worker2|Worker|

### Monitoring stack:
|Tool|Role|
|---|---|
|Grafana|Presentation|
|Loki|Log aggregator and monitor|
|Mimir|Long-term storage for metrics|
|Prometheus|Time-series metrics scraper|
|Promtail|Log collector|

### Tree:
```
kind-lgmp/
├── README.md
├── config
│   ├── grafana-datasources.yml
│   ├── mimir.yml
│   ├── prometheus.yml
│   └── promtail.yml
├── destroy-lgmp.sh
├── docker-compose.yml
└── kind
    ├── auth
    │   ├── prometheus-kubeconfig.yaml
    │   └── prometheus-token
    ├── deploy-kind.sh
    ├── destroy-kind.sh
    ├── kind-cluster.yaml
    ├── kind-data
    │   ├── control-plane
    │   ├── worker1
    │   └── worker2
    ├── rbac
    │   └── prometheus-kind.yaml
    ├── start-kind.sh
    └── stop-kind.sh
```

## How to start

### Preparation

#### Docker resource requirements:
|Resource|Recommended qty|
|---|---|
|CPU|4+|
|Memory|4-6GB+|

NOTE: There is a memory limit set on all services, to prevent OOM Killer issues. The total amount must not exceed the memory allocated in:
- Docker Desktop > Settings > Resources > Memory Limit

In this implementation it is configured for a total of 8.5GB memory. If it's over your local machine specs, edit the limits inside: `docker-compose.yml`
```yaml
services:
  grafana:
    image: grafana/grafana:latest
    deploy:
      resources:
        limits:
          memory: 1GB # <- IF NEEDED EDIT THESE VALUES IN SERVICES
```
### Deployment
- Deploy and configure Kind:
```bash
cd kind
./deploy-kind.sh
```
- Deploy monitoring stack from root directory containing `docker-compose.yml`:
```bash
cd ..
docker-compose up -d
```

### Connect locally
- Grafana: [http://localhost:3000](http://localhost:3000)
- Prometheus: [http://localhost:9090](http://localhost:9090)
- Kind:
```bash
kubectl config use-context kind-lab
kubectl get nodes
# etc
```
- Enjoy!

### Power-off and deletion
Kind and lgmp can be stopped and started again when needed. Data will persist in the respective volumes.

Deployments can be deleted entirely (persistent data included) by using the scripts below.
```bash
# To stop/start lgmp
docker compose stop
docker compose start

# To stop/start kind
# Kind has no built-in for stop/start
# We use bash scripts that wrap docker cmds
cd kind
./stop-kind.sh
./start-kind.sh

# To delete lgmp entirely including persistent data
./destroy-lgmp.sh

# To delete kind entirely including persistent data
cd kind
./destroy-kind.sh
```
### Troubleshooting
If encountering authentication errors when docker is trying to pull images:
```
Image grafana/grafana:latest  Error authentication required - personal access token is expired
```
You can temporarily logout from Docker:
```bash
docker logout
```
Grafana is a public image and will be pulled without being logged into dockerhub.
