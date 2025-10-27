# employeeManagement

A Spring Boot employee management demo application.

## Prerequisites
- Java 21
- Maven (or use the included `mvnw.cmd`)
- Docker (optional, for container builds)
- kubectl (optional, for Kubernetes deploy)

## Build and run locally
Open a Windows cmd.exe and run:

```bat
cd "C:\Users\vamsi\Spring Boot Projects\employeeManagement\employeeManagement"
:: Build (skip tests)
mvnw.cmd -B -DskipTests package
:: Run
java -jar target\employeeManagement-0.0.1-SNAPSHOT.jar
```

## Docker
Build and push a Docker image (replace `<username>` with your Docker Hub or registry username):

```bat
cd "C:\Users\vamsi\Spring Boot Projects\employeeManagement\employeeManagement"
docker build -t <username>/employee-management:latest .
docker push <username>/employee-management:latest
```

## Kubernetes
Manifests are in the `k8s/` folder. A helper script `k8s\deploy.cmd` automates build, push and deploy steps.

Example apply commands (if you already pushed the image and updated `k8s/deployment.yaml`):

```bat
kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml
kubectl get pods -n employee-management
kubectl port-forward svc/employee-management 8080:80 -n employee-management
```

## Git & GitHub
A helper script `scripts\git_push.cmd` is provided to initialize the repo and create/push to GitHub using either the `gh` CLI or a `GITHUB_TOKEN`.

Example:

```bat
cd "C:\Users\vamsi\Spring Boot Projects\employeeManagement\employeeManagement"
scripts\git_push.cmd employee-management-repo public
```

## CI (GitHub Actions)
A CI workflow is included at `.github/workflows/ci.yml`. It:
- Builds with JDK 21 and runs tests
- Optionally logs into Docker Hub and pushes the image when the following repository secrets are set:
  - `DOCKERHUB_USERNAME`
  - `DOCKERHUB_TOKEN`

To enable Docker pushes from CI, add those secrets in your GitHub repository settings.

## Next steps / Recommendations
- Review `k8s/deployment.yaml` and replace the placeholder image `your-docker-username/employee-management:latest` with your pushed image, or use `k8s\deploy.cmd` to automate the build/push flow.
- If your container image is in a private registry, create an image pull secret and uncomment the `imagePullSecrets` block in `k8s/deployment.yaml`.
- Consider enabling GitHub Actions (it auto-runs on push) and adding additional workflows for releases or Kubernetes deploys.

If you want, I can:
- Add a `deploy` job to the GitHub Actions workflow that deploys to your cluster (requires secure KUBECONFIG or cluster credentials in secrets).
- Create a `deploy.sh` for Unix-like environments.
- Open a PR with these changes or push them to GitHub for you (if you provide access/setup instructions).
