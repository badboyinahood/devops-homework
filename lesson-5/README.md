# Lesson 5 — AWS Infrastructure with Terraform

## Overview

This project provisions modular AWS infrastructure using
Terraform in the eu-north-1 (Stockholm) region.

## Project Structure

```text
lesson-5/
├── main.tf
├── backend.tf
├── outputs.tf
├── README.md
├── .gitignore
├── .terraform.lock.hcl
└── modules/
    ├── s3-backend/
    │   ├── s3.tf
    │   ├── dynamodb.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── vpc/
    │   ├── vpc.tf
    │   ├── routes.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── ecr/
        ├── ecr.tf
        ├── variables.tf
        └── outputs.tf
```

## Modules

### S3 Backend

- S3 bucket for remote Terraform state.
- S3 versioning enabled.
- AES256 server-side encryption.
- Public access blocked.
- DynamoDB table for state locking.
- Bucket URL and DynamoDB table name outputs.

### VPC

- VPC CIDR: 10.0.0.0/16.
- Three public and three private subnets.
- Three Availability Zones.
- Internet Gateway.
- NAT Gateway with Elastic IP.
- Public and private route tables.

| Availability Zone | Public Subnet | Private Subnet |
|---|---|---|
| eu-north-1a | 10.0.1.0/24 | 10.0.4.0/24 |
| eu-north-1b | 10.0.2.0/24 | 10.0.5.0/24 |
| eu-north-1c | 10.0.3.0/24 | 10.0.6.0/24 |

A single NAT Gateway is used to reduce infrastructure costs.
This introduces a single point of failure for private
subnet internet access.

### ECR

- Private Elastic Container Registry repository.
- Automatic image scanning on push.
- Immutable image tags.
- AES256 encryption.
- Account-scoped push and pull repository policy.
- Repository URL, name and ARN outputs.

## Prerequisites

- Terraform >= 1.10 and < 2.0.
- AWS CLI v2.
- AWS credentials or an EC2 IAM role.
- Permissions to manage S3, DynamoDB, VPC and ECR.
- EC2 permission: ec2:DescribeAddressesAttribute.

Tested with Terraform 1.17.3 and AWS provider 6.x.

No static AWS credentials are stored in the repository.

## Deployment

Run all commands from the lesson-5 directory.

### 1. Bootstrap the Remote Backend

The S3 bucket and DynamoDB table must exist before
initializing the remote backend.

```bash
mv backend.tf backend.tf.disabled
terraform init
terraform plan -target=module.s3_backend -parallelism=1 -out=backend.tfplan
terraform apply -parallelism=1 backend.tfplan
```

### 2. Enable Remote State

```bash
mv backend.tf.disabled backend.tf
terraform init -migrate-state
```

Confirm state migration when prompted.

The remote state key is lesson-5/terraform.tfstate.

DynamoDB-based locking is deprecated in newer Terraform
versions but is intentionally retained to satisfy the
assignment requirements.

When deploying to another AWS account, update the globally
unique S3 bucket name in both main.tf and backend.tf.

### 3. Deploy Infrastructure

```bash
terraform fmt -check -recursive
terraform validate
terraform plan -parallelism=1 -out=infra.tfplan
terraform apply -parallelism=1 infra.tfplan
```

### 4. Verify Infrastructure

```bash
terraform output
terraform state list
terraform plan -parallelism=1
```

The expected final plan is:

```text
No changes. Your infrastructure matches the configuration.
```

## Safe Infrastructure Cleanup

Do not destroy the remote backend while Terraform
is still using it.

### 1. Destroy VPC and ECR

```bash
terraform plan -destroy \
  -target=module.vpc \
  -target=module.ecr \
  -parallelism=1 \
  -out=destroy-infra.tfplan

terraform apply -parallelism=1 destroy-infra.tfplan
terraform state list
```

Only the five S3 backend resources should remain.

If container images have been uploaded to ECR, remove
the project's images before destroying the repository.

### 2. Migrate State Back to Local Storage

```bash
mv backend.tf backend.tf.disabled
terraform init -migrate-state
ls -lh terraform.tfstate
terraform state list
```

Confirm migration when prompted.

Verify that the local state contains the five remaining
backend resources before deleting any remote state objects.

### 3. Empty the Versioned S3 Bucket

List all object versions and delete markers:

```bash
aws s3api list-object-versions \
  --bucket badboyinahood-lesson-5-tfstate-eu-north-1 \
  --region eu-north-1
```

Delete only the versions and delete markers belonging to
lesson-5/terraform.tfstate.

For each listed version or delete marker, use:

```bash
aws s3api delete-object \
  --bucket badboyinahood-lesson-5-tfstate-eu-north-1 \
  --key lesson-5/terraform.tfstate \
  --version-id VERSION_ID \
  --region eu-north-1
```

Replace VERSION_ID with the actual version ID.

Verify that the bucket contains no remaining versions
or delete markers before proceeding.

### 4. Destroy the Remaining Backend Resources

```bash
terraform plan -destroy -parallelism=1 -out=destroy-backend.tfplan
terraform apply -parallelism=1 destroy-backend.tfplan
terraform state list
```

The final state list should be empty.

### 5. Restore Backend Configuration

```bash
mv backend.tf.disabled backend.tf
```

Repeat the bootstrap procedure before deploying again.

## Verification Results

- Successfully provisioned 25 Terraform-managed resources.
- Verified remote state storage and encryption.
- Verified six subnets across three Availability Zones.
- Verified active Internet Gateway and NAT Gateway routes.
- Verified ECR scanning, encryption and tag immutability settings.
- Final Terraform plan reported no changes.
- Successfully destroyed all 25 managed resources.
- Final Terraform state was empty.

Network connectivity from workload instances and actual
ECR image uploads were not tested.

## Cost and Security Notes

- NAT Gateway and public IPv4 addresses incur AWS charges.
- Destroy unused infrastructure after testing.
- The original EC2 development instance is managed separately.
- Terraform state, plan files and credentials must not be
  committed to Git.
- The provider dependency lock file is committed.
- Parallelism is limited to reduce memory consumption
  on small EC2 instances.
