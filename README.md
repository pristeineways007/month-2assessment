# MuchToDo - Containerization Assessment

A Golang + MongoDB backend API containerized with Docker and deployed to Kubernetes using Kind.

---

## Project Structure
container--assessment/
├── much-to-do/                    # Application source code
├── Dockerfile                     # Multi-stage Docker build
├── docker-compose.yml             # Local development setup
├── .dockerignore                  # Files excluded from Docker build
├── kubernetes/
│   ├── namespace.yaml
│   ├── mongodb/
│   │   ├── mongodb-secret.yaml
│   │   ├── mongodb-configmap.yaml
│   │   ├── mongodb-pvc.yaml
│   │   ├── mongodb-deployment.yaml
│   │   └── mongodb-service.yaml
│   ├── backend/
│   │   ├── backend-secret.yaml
│   │   ├── backend-configmap.yaml
│   │   ├── backend-deployment.yaml
│   │   └── backend-service.yaml
│   └── ingress.yaml
├── scripts/
│   ├── docker-build.sh
│   ├── docker-run.sh
│   ├── k8s-deploy.sh
│   └── k8s-cleanup.sh
├── evidence/                      # Screenshots of deployment
└── README.md

---

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Kind](https://kind.sigs.k8s.io/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)

---

## Phase 1: Docker Setup

### Build the image

```bash
bash scripts/docker-build.sh
```

### Run with Docker Compose

```bash
bash scripts/docker-run.sh
```

This starts both the backend and MongoDB containers.

- API: http://localhost:8080
- Health check: http://localhost:8080/health

### Stop

```bash
docker compose down
```

---

## Phase 2: Kubernetes Deployment

### Deploy to Kind

```bash
bash scripts/k8s-deploy.sh
```

This will:
1. Create a Kind cluster named `muchtodo-cluster`
2. Set `vm.max_map_count` for MongoDB compatibility
3. Build and load the Docker image into the cluster
4. Apply all Kubernetes manifests
5. Wait for all pods to be ready

### Verify deployment

```bash
kubectl get all -n muchtodo
kubectl get ingress -n muchtodo
```

### Access the application

```bash
kubectl port-forward service/backend-service 8081:8080 -n muchtodo
```

Then visit:
- Health check: http://localhost:8081/health
- API: http://localhost:8081/

### Cleanup

```bash
bash scripts/k8s-cleanup.sh
```

---

## Environment Variables

| Variable             | Default      | Description                  |
|----------------------|--------------|------------------------------|
| PORT                 | 8080         | Server port                  |
| MONGO_URI            | (required)   | MongoDB connection string     |
| DB_NAME              | much_todo_db | MongoDB database name         |
| JWT_SECRET_KEY       | (required)   | JWT signing secret            |
| JWT_EXPIRATION_HOURS | 72           | JWT token expiry in hours     |
| ENABLE_CACHE         | false        | Enable Redis caching          |
| LOG_LEVEL            | info         | Log level                     |
| LOG_FORMAT           | text         | Log format                    |

---

## Key Implementation Notes

- Multi-stage Dockerfile keeps the final image lean (~76MB)
- Non-root user (`appuser`) runs the binary for security
- Viper reads config from a `.env` file baked into the image
- MongoDB requires `vm.max_map_count=2000000` in the Kind node
- Backend waits for MongoDB to be healthy before starting
- 2 backend replicas run in Kubernetes for high availability
