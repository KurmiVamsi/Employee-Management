@echo off
REM deploy.cmd - Build, push Docker image, and deploy to Kubernetes (Windows cmd.exe)
REM Usage: deploy.cmd <docker-username> [image-tag]

if "%1"=="" (
  echo Usage: %~n0 ^<docker-username^> [image-tag]
  exit /b 1
)
set "USER=%~1"
set "TAG=%~2"
if "%TAG%"=="" set "TAG=latest"

REM Move to project root (script is located in k8s\)
pushd "%~dp0\.."

echo Building project jar (skip tests)...
if exist mvnw.cmd (
  call mvnw.cmd -B -DskipTests package
) else (
  call mvn -B -DskipTests package
)
if errorlevel 1 (
  echo Maven build failed. Aborting.
  popd
  exit /b 1
)

echo Building Docker image %USER%/employee-management:%TAG% ...
docker build -t %USER%/employee-management:%TAG% .
if errorlevel 1 (
  echo Docker build failed. Aborting.
  popd
  exit /b 1
)

echo Pushing Docker image...
docker push %USER%/employee-management:%TAG%
if errorlevel 1 (
  echo Docker push failed. Ensure you are logged in (docker login) and the image name is correct.
  popd
  exit /b 1
)

echo Applying Kubernetes manifests...
kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml
if errorlevel 1 (
  echo kubectl apply failed. Aborting.
  popd
  exit /b 1
)

echo Updating deployment image to %USER%/employee-management:%TAG% ...
kubectl set image deployment/employee-management employee-management=%USER%/employee-management:%TAG% -n employee-management
if errorlevel 1 (
  echo kubectl set image failed. Aborting.
  popd
  exit /b 1
)

echo Waiting for rollout to complete...
kubectl rollout status deployment/employee-management -n employee-management
if errorlevel 1 (
  echo Rollout failed or timed out. Check 'kubectl get pods -n employee-management' and 'kubectl logs'.
  popd
  exit /b 1
)

REM Done
popd
echo Deployment script finished successfully.
exit /b 0
