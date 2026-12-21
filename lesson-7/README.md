# Lesson 7 — Amazon EKS, ECR and Helm

## Overview

This project provisions AWS infrastructure using Terraform
and deploys a Django application to Amazon EKS using Helm
in the eu-north-1 (Stockholm) region.

The Django Docker image is reused from Lesson 4.
The VPC, ECR and remote backend modules are based on Lesson 5.

## Project Structure

```text
lesson-7/
├── main.tf
├── backend.tf
├── outputs.tf
├── README.md
├── .gitignore
├── .terraform.lock.hcl
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   └── eks/
│       ├── eks.tf
│       ├── variables.tf
│       └── outputs.tf
└── charts/
    └── django-app/
        ├── Chart.yaml
        ├── values.yaml
        └── templates/
            ├── deployment.yaml
            ├── service.yaml
            ├── hpa.yaml
            ├── configmap.yaml
            ├── postgres.yaml
            └── migration-job.yaml
```

## Infrastructure

### S3 Backend

- S3 bucket for remote Terraform state.
- S3 versioning and AES256 encryption.
- Public access blocked.
- DynamoDB table for state locking.

### VPC

- VPC CIDR: 10.0.0.0/16.
- Three public and three private subnets.
- Three Availability Zones.
- Internet Gateway.
- NAT Gateway with Elastic IP.
- Public and private route tables.
- Kubernetes subnet discovery tags.

| Availability Zone | Public Subnet | Private Subnet |
|---|---|---|
| eu-north-1a | 10.0.1.0/24 | 10.0.4.0/24 |
| eu-north-1b | 10.0.2.0/24 | 10.0.5.0/24 |
| eu-north-1c | 10.0.3.0/24 | 10.0.6.0/24 |

The Lesson 5 infrastructure was previously destroyed.
Lesson 7 recreates the same VPC architecture using
the existing Terraform modules.

A single NAT Gateway is used to reduce costs.

### ECR

- Private repository: lesson-7-ecr.
- Immutable image tags.
- Automatic image scanning on push.
- AES256 encryption.
- Django image tag: 1.0.0.

### EKS

- Cluster name: lesson-7-eks.
- Kubernetes version: 1.35.
- Managed node group: lesson-7-eks-nodes.
- Two m7i-flex.large worker nodes.
- Amazon Linux 2023.
- 20 GiB disk per node.
- Worker nodes deployed in private subnets.
- Dedicated IAM roles for the cluster and worker nodes.
- Restricted public Kubernetes API endpoint.
- Private Kubernetes API endpoint enabled.

## Helm Chart

| Component | Configuration |
|---|---|
| Chart | django-app |
| Chart version | 0.1.0 |
| Namespace | lesson-7 |
| Django container port | 8000 |
| Service type | LoadBalancer |
| Service port | 80 |
| Minimum replicas | 2 |
| Maximum replicas | 6 |
| HPA CPU target | 70% |
| CPU request | 100m |
| CPU limit | 500m |
| Memory request | 128Mi |
| Memory limit | 256Mi |
| Database | PostgreSQL 16 |

Application configuration is managed through a ConfigMap.

Sensitive environment variables are provided through
a separately created Kubernetes Secret.

The PostgreSQL database is exposed internally through
a ClusterIP Service named db.

Database migrations are executed automatically using
a Helm post-install and post-upgrade Job.

ConfigMap changes trigger a Django Deployment rollout
through a checksum annotation.

## Prerequisites

- Terraform >= 1.10 and < 2.0.
- AWS CLI v2.
- Docker.
- kubectl.
- Helm 3.
- OpenSSL.
- AWS credentials or an EC2 IAM role.
- Permissions to manage S3, DynamoDB, VPC, ECR,
  EKS and the required IAM roles.

Tested with Terraform 1.17.3, AWS provider 6.x,
kubectl 1.35.0 and Helm 3.22.2.

Before deploying in another environment, update:

- S3 bucket name in main.tf and backend.tf.
- Allowed public EKS API access CIDR in main.tf.
- ECR repository URL in charts/django-app/values.yaml.

No static AWS credentials or application passwords
are stored in the repository.

## Deployment

Run all commands from the lesson-7 directory.

### 1. Bootstrap the Remote Backend

```bash
mv backend.tf backend.tf.disabled

terraform init

terraform plan \
  -target=module.s3_backend \
  -parallelism=1 \
  -out=backend.tfplan

terraform apply -parallelism=1 backend.tfplan
```

### 2. Enable Remote State

```bash
mv backend.tf.disabled backend.tf

terraform init -migrate-state
```

Confirm state migration when prompted.

The remote state key is lesson-7/terraform.tfstate.

DynamoDB-based locking is deprecated in newer Terraform
versions but is retained for the assignment requirements.

### 3. Deploy AWS Infrastructure

```bash
terraform fmt -check -recursive

terraform validate

terraform plan -parallelism=1 -out=infra.tfplan

terraform apply -parallelism=1 infra.tfplan
```

### 4. Configure Kubernetes Access

```bash
aws eks update-kubeconfig \
  --region eu-north-1 \
  --name lesson-7-eks

kubectl get nodes -o wide

kubectl get pods -n kube-system
```

Both worker nodes should be in the Ready state.

### 5. Push the Django Image to ECR

The following commands reuse the Docker image built
during Lesson 4.

```bash
ECR_URL=$(terraform output -raw ecr_repository_url)

aws ecr get-login-password --region eu-north-1 | \
  docker login --username AWS --password-stdin \
  "${ECR_URL%/*}"

docker tag lesson-4-web:latest "$ECR_URL:1.0.0"

docker push "$ECR_URL:1.0.0"

docker logout "${ECR_URL%/*}"
```

If the local image does not exist, build the Lesson 4
web image first using its Docker Compose configuration.

Verify the uploaded image:

```bash
aws ecr describe-images \
  --repository-name lesson-7-ecr \
  --region eu-north-1
```

### 6. Install Metrics Server

```bash
kubectl apply -f \
  https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

kubectl rollout status deployment/metrics-server \
  -n kube-system \
  --timeout=180s

kubectl top nodes
```

Metrics Server provides CPU and memory metrics required
by the Horizontal Pod Autoscaler.

### 7. Create Namespace and Secret

```bash
kubectl create namespace lesson-7

kubectl -n lesson-7 create secret generic django-app-secret \
  --from-literal=DJANGO_SECRET_KEY="$(openssl rand -hex 32)" \
  --from-literal=POSTGRES_PASSWORD="$(openssl rand -hex 24)"
```

### 8. Deploy the Helm Chart

```bash
helm lint charts/django-app

helm install django-app charts/django-app \
  --namespace lesson-7 \
  --wait \
  --timeout 10m
```

### 9. Configure Public Application Access

Retrieve the AWS LoadBalancer hostname:

```bash
LB_HOST=$(kubectl get svc django-app \
  -n lesson-7 \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

echo "$LB_HOST"
```

Update Django ALLOWED_HOSTS:

```bash
helm upgrade django-app charts/django-app \
  --namespace lesson-7 \
  --set-string config.DJANGO_ALLOWED_HOSTS="$LB_HOST" \
  --wait \
  --timeout 10m
```

The application is accessible through the public
AWS LoadBalancer DNS hostname rather than a fixed IP.

### 10. Verify the Application

```bash
kubectl get deployment,pods,svc,hpa -n lesson-7

curl -I --max-time 30 "http://$LB_HOST/admin/login/"

kubectl exec -n lesson-7 deployment/django-app -- \
  python manage.py shell -c \
  "from django.db import connection; connection.ensure_connection(); print('PostgreSQL connection: OK')"
```

Expected HTTP response:

```text
HTTP/1.1 200 OK
```

Expected database connection result:

```text
PostgreSQL connection: OK
```

## Horizontal Pod Autoscaler Test

### Generate HTTP Load

The following temporary Pod sends concurrent HTTP
requests through the internal Kubernetes Service.

```bash
kubectl run load-generator \
  --namespace lesson-7 \
  --image=busybox:1.36 \
  --restart=Never \
  --env="TARGET_HOST=$LB_HOST" \
  --command -- sh -c '
for i in $(seq 1 20); do
  (
    while true; do
      wget -q -O /dev/null \
        --header="Host: $TARGET_HOST" \
        http://django-app/admin/login/
    done
  ) &
done
sleep 240
'
```

Monitor HPA:

```bash
kubectl get hpa -n lesson-7 -w
```

Stop monitoring with Ctrl+C.

Remove the load generator:

```bash
kubectl delete pod load-generator -n lesson-7
```

Monitor HPA again to verify automatic scale-down.

### Actual Test Results

| Test stage | CPU utilization | Replicas |
|---|---|---|
| Initial state | 5% | 2 |
| Load detected | 365% | 2 |
| Scale-up | 455% | 4 |
| Maximum replicas | 464% | 6 |
| Load removed | 38% | 6 |
| Stabilization | 4-5% | 6 |
| Scale-down | 4% | 4 |
| Final state | 5% | 2 |

CPU utilization is measured relative to the configured
CPU request, which explains values above 100%.

The HPA successfully increased the number of Django
replicas from 2 to 6 and subsequently reduced it
from 6 to 2 after the stabilization period.

## Verification Results

- Successfully provisioned 33 Terraform-managed resources.
- Verified two EKS worker nodes in Ready state.
- Verified Kubernetes system components.
- Successfully pushed Django image 1.0.0 to ECR.
- Helm chart lint completed successfully.
- Successfully installed and upgraded the Helm release.
- Verified public LoadBalancer access with HTTP 200 OK.
- Verified Django connection to PostgreSQL.
- Verified database name: django_db.
- Verified CPU and memory metrics.
- Verified automatic HPA scale-up and scale-down.
- Final Django Deployment: 2/2 Ready.
- Final PostgreSQL Deployment: 1/1 Ready.
- Final HPA CPU utilization: 5%.
- All final application Pods were Running with zero restarts.
- Successfully destroyed all 33 Terraform-managed resources.
- Verified the final Terraform state was empty.
- Confirmed AWS LoadBalancer removal through the AWS Console.

The public endpoint used during testing was:

```text
http://a680e1eccb520414b8ac08502ec403ee-1691768059.eu-north-1.elb.amazonaws.com/admin/login/
```

This endpoint is temporary and will become unavailable
after infrastructure cleanup.

## Safe Infrastructure Cleanup

Do not destroy the remote backend while Terraform
is still using it.

### 1. Remove Kubernetes Workloads

```bash
helm uninstall django-app \
  --namespace lesson-7 \
  --wait \
  --timeout 10m

kubectl delete namespace lesson-7
```

Verify that the AWS LoadBalancer and its associated
resources have been removed before destroying the VPC.

### 2. Remove ECR Images

```bash
aws ecr batch-delete-image \
  --repository-name lesson-7-ecr \
  --image-ids imageTag=1.0.0 \
  --region eu-north-1

aws ecr list-images \
  --repository-name lesson-7-ecr \
  --region eu-north-1
```

If untagged image manifests remain, delete them using
their actual image digests:

```bash
aws ecr batch-delete-image \
  --repository-name lesson-7-ecr \
  --image-ids imageDigest=IMAGE_DIGEST \
  --region eu-north-1
```

Verify that the repository is empty before proceeding.

### 3. Destroy EKS, VPC and ECR

```bash
terraform plan -destroy \
  -target=module.eks \
  -target=module.vpc \
  -target=module.ecr \
  -parallelism=1 \
  -out=destroy-infra.tfplan

terraform apply -parallelism=1 destroy-infra.tfplan

terraform state list
```

Only the five remote backend resources should remain.

### 4. Migrate State Back to Local Storage

```bash
mv backend.tf backend.tf.disabled

terraform init -migrate-state

ls -lh terraform.tfstate

terraform state list
```

Confirm state migration when prompted.

Verify that the local state contains the remaining
backend resources before deleting remote state objects.

### 5. Empty the Versioned S3 Bucket

```bash
aws s3api list-object-versions \
  --bucket badboyinahood-lesson-7-tfstate-eu-north-1 \
  --region eu-north-1
```

Delete only versions and delete markers belonging to
lesson-7/terraform.tfstate.

For each version or delete marker:

```bash
aws s3api delete-object \
  --bucket badboyinahood-lesson-7-tfstate-eu-north-1 \
  --key lesson-7/terraform.tfstate \
  --version-id VERSION_ID \
  --region eu-north-1
```

Verify that the bucket is empty.

### 6. Destroy the Remaining Backend Resources

```bash
terraform plan -destroy \
  -parallelism=1 \
  -out=destroy-backend.tfplan

terraform apply -parallelism=1 destroy-backend.tfplan

terraform state list
```

The final Terraform state should be empty.

### 7. Restore Backend Configuration

```bash
mv backend.tf.disabled backend.tf
```

Repeat the bootstrap procedure before deploying again.

## Cost and Security Notes

- EKS, EC2 worker nodes, NAT Gateway, LoadBalancer
  and public IPv4 addresses may incur AWS charges.
- Destroy unused infrastructure after testing.
- The original EC2 development instance is managed separately.
- Terraform state, plan files and credentials must not
  be committed to Git.
- The Terraform provider lock file is committed.
- Terraform parallelism is limited to reduce memory usage.
- The initial t3.medium node group failed because of
  AWS account instance-type eligibility restrictions.
- The instance type was changed to m7i-flex.large,
  which was accepted by the AWS account.
- Instance-type eligibility does not guarantee zero charges.
- A single NAT Gateway reduces costs but introduces
  a single point of failure.
- PostgreSQL uses ephemeral emptyDir storage.
  Database data is lost if its Pod is replaced.
- Django uses its built-in development server.
- Public access uses HTTP without TLS.
- Ingress, custom domain, TLS and cert-manager are
  optional assignment components and are not implemented.
- Metrics Server is installed using the latest release
  manifest rather than a pinned version.
- This infrastructure is intended for educational
  purposes and is not a production-ready environment.
