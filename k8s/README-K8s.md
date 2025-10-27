This README explains how to deploy the `employeeManagement` Spring Boot application to a Kubernetes cluster.

Prerequisites
- Docker (or Docker Desktop / container runtime)
- kubectl configured for your cluster (or minikube)
- (Optional) an account on a container registry (Docker Hub, GHCR, etc.) to push the image

Overview
- Build the jar (or rely on the Dockerfile's build stage)
- Build and push a container image
- Apply the Kubernetes manifests in `k8s/deployment.yaml`

1) Build the jar locally (optional)
```bat
cd "C:\Users\vamsi\Spring Boot Projects\employeeManagement\employeeManagement"
mvnw.cmd -B -DskipTests package
```

2) Build and push the Docker image
- Example using Docker Hub (replace <username> with your Docker Hub username):
```bat
cd "C:\Users\vamsi\Spring Boot Projects\employeeManagement\employeeManagement"
rem Build the image locally
docker build -t <username>/employee-management:latest .
rem Login and push
docker login
docker push <username>/employee-management:latest
```

- If you use a private registry, tag and push appropriately and create an image pull secret in Kubernetes.

3) Deploy to Kubernetes
```bat
kubectl apply -f k8s/deployment.yaml
```

Verify
```bat
kubectl get ns
kubectl get deployments -n employee-management
kubectl get pods -n employee-management
kubectl get svc -n employee-management
```

Accessing the service
- If your cluster provides a LoadBalancer (cloud), note the external IP from `kubectl get svc -n employee-management` and open it in a browser.
- For local clusters (minikube / Docker Desktop), you can port-forward:
```bat
kubectl port-forward svc/employee-management 8080:80 -n employee-management
```
Then open http://localhost:8080

Minikube specific (alternative to building/pushing image to registry)
```bat
cd "C:\Users\vamsi\Spring Boot Projects\employeeManagement\employeeManagement"
minikube image build -t employee-management:latest .
kubectl apply -f k8s/deployment.yaml
minikube service employee-management -n employee-management
```

Notes
- The manifest uses `/actuator/health` for liveness/readiness probes. If actuator endpoints are disabled or on a different path/port, update the probes accordingly.
- Replace `your-docker-username/employee-management:latest` in `k8s/deployment.yaml` with the image you pushed.
- If using a private registry, create a Kubernetes secret and add `imagePullSecrets` to the pod spec.

Need help?
- If you want, I can update the manifest to use an explicit image name, add imagePullSecrets, or generate a Helm chart.

