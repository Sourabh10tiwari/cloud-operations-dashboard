# Cloud Operations Dashboard

A containerized Flask application demonstrating Docker, AWS infrastructure provisioning, Kubernetes orchestration, Helm deployments, and Jenkins CI/CD automation.

## Project Overview

This project demonstrates an end-to-end cloud and DevOps workflow, from building and containerizing an application to deploying it on AWS container platforms and Kubernetes.

### Architecture and Technologies

| Component | Technology |
|---|---|
| Application | Python, Flask |
| Containerization | Docker, Docker Compose |
| Container Registry | Amazon ECR |
| AWS Container Platform | Amazon ECS with Fargate |
| Infrastructure as Code | Terraform |
| Kubernetes | Kubernetes, kind, Amazon EKS |
| Kubernetes Package Management | Helm |
| CI/CD | Jenkins |
| Monitoring | AWS CloudWatch |

### Architecture Highlights

- **Application:** Flask dashboard exposing `/`, `/health`, and `/api/status` endpoints.
- **Containerization:** Docker image configured to run using a non-root application user.
- **Container Registry:** Amazon Elastic Container Registry (ECR).
- **AWS Deployment:** Amazon ECS with AWS Fargate.
- **Infrastructure Provisioning:** Terraform modules for ECR, ECS, and IAM.
- **Kubernetes:** Local Kubernetes testing with kind and deployment to Amazon EKS.
- **Helm:** Reusable Helm chart for Kubernetes application deployment.
- **CI/CD:** Jenkins pipeline for building images, pushing them to ECR, and deploying to ECS and EKS.

> **Infrastructure ownership:** Terraform manages the ECR repository, ECS resources, and IAM roles. The ECS configuration uses an existing VPC and subnet IDs supplied through variables. EKS is provisioned separately using `eksctl` and `eks-cluster.yaml`. Terraform does not create the EKS cluster, VPC, or subnets.

---

## Repository Structure

```text
cloud-operations-dashboard/
├── app.py
├── Dockerfile
├── .dockerignore
├── compose.yaml
├── requirements.txt
├── Jenkinsfile
├── Jenkinsfile.eks
├── eks-cluster.yaml
│
├── kubernetes/
│
├── helm/
│   └── cloudops-dashboard/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│
├── jenkins/
│
└── terraform/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── backend.hcl.example
    ├── terraform.tfvars.example
    └── modules/
        ├── ecr/
        ├── ecs/
        └── iam/
```

---

## Prerequisites

Install the tools required for the components you want to work with:

- Git
- Docker and Docker Compose
- AWS CLI
- Terraform
- kubectl
- Helm
- eksctl (for EKS cluster provisioning)
- Jenkins (for CI/CD)

You also need an AWS account with the appropriate permissions to create and manage the required resources.

---

## 1. Clone the Repository

```bash
git clone https://github.com/Sourabh10tiwari/cloud-operations-dashboard.git

cd cloud-operations-dashboard
```

## 2. Run the Application Locally

### Build the Docker Image

```bash
docker build -t cloud-operations-dashboard .
```

### Run the Container

```bash
docker run --rm -p 5000:5000 cloud-operations-dashboard
```

### Verify the Application

Open the application:

```text
http://localhost:5000
```

Check the health endpoint:

```bash
curl http://localhost:5000/health
```

### Alternatively, Use Docker Compose

```bash
docker compose up --build
```

---

## 3. Provision AWS Infrastructure Using Terraform

Terraform manages the following AWS resources:

- Amazon ECR repository
- ECS cluster
- ECS task definition
- ECS service
- ECS security group
- IAM roles and policies

### Step 1: Create an S3 Backend Bucket

Create an S3 bucket for Terraform remote state before initializing Terraform.

Enable bucket versioning and configure appropriate security settings.

### Step 2: Prepare Configuration Files

From the repository root:

```bash
cp terraform/backend.hcl.example terraform/backend.hcl

cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Update both files with your AWS environment details.

Configure:

- S3 backend bucket and state key
- AWS region
- Existing VPC ID
- Subnet IDs
- Docker image tag
- Allowed IP address

### Step 3: Initialize Terraform

```bash
terraform -chdir=terraform init -backend-config=backend.hcl
```

### Step 4: Validate Configuration

```bash
terraform -chdir=terraform validate
```

### Step 5: Review the Execution Plan

```bash
terraform -chdir=terraform plan
```

### Step 6: Apply the Configuration

After reviewing the plan:

```bash
terraform -chdir=terraform apply
```

> **Important:** The ECS service is configured with a desired task count of `0`. This prevents ECS tasks from running continuously and helps control costs. The Jenkins pipeline updates the ECS task definition and service configuration but does not start ECS tasks while the desired count remains zero.

---

## 4. Provision Amazon EKS Using eksctl

EKS is managed separately from the Terraform configuration.

The repository contains `eks-cluster.yaml`, which defines the EKS cluster configuration.

### Step 1: Review the Cluster Configuration

Before creating a cluster, edit:

```text
eks-cluster.yaml
```

Review the following settings:

- Cluster name
- AWS region
- Kubernetes version
- Public API access CIDR
- EC2 instance type
- Managed node group capacity

Replace the `YOUR_PUBLIC_IP/32` placeholder in `publicAccessCIDRs` with your own public IP address in CIDR notation.

### Step 2: Create the EKS Cluster

```bash
eksctl create cluster -f eks-cluster.yaml
```

### Step 3: Configure kubectl

```bash
aws eks update-kubeconfig \
  --region ap-southeast-2 \
  --name cloudops-eks
```

### Step 4: Verify Cluster Connectivity

```bash
kubectl get nodes
```

```bash
kubectl get namespaces
```

> **Note:** The cluster creation command provisions AWS resources and can incur charges. Do not run it against an existing or shared cluster without checking its ownership and configuration.

---

## 5. Deploy the Application to Kubernetes Using Helm

The project includes a Helm chart located at:

```text
helm/cloudops-dashboard/
```

Ensure the application image has been built and pushed to Amazon ECR and that the EKS worker nodes have permission to pull it.

### Step 1: Deploy Using Helm

```bash
helm upgrade --install cloudops-dashboard-helm \
  ./helm/cloudops-dashboard \
  --namespace default \
  --set image.repository=YOUR_AWS_ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com/cloud-operations-dashboard \
  --set image.tag=YOUR_IMAGE_TAG \
  --wait \
  --timeout 5m
```

Replace the account ID and image tag with your actual values.

### Step 2: Verify Kubernetes Resources

Check deployments:

```bash
kubectl get deployments
```

Check pods:

```bash
kubectl get pods
```

Check services:

```bash
kubectl get services
```

### Helm Chart Components

The chart contains templates for:

- Deployment
- Service
- ConfigMap
- ServiceAccount
- Ingress
- HTTPRoute
- HorizontalPodAutoscaler (HPA)

Review `values.yaml` and the templates to understand which resources are enabled and how they are configured.

---

## 6. Jenkins CI/CD Pipeline

The repository includes Jenkins pipeline definitions:

- `Jenkinsfile`
- `Jenkinsfile.eks`

The root `Jenkinsfile` contains the pipeline for building and pushing Docker images to ECR and performing ECS and EKS deployment steps.

### Pipeline Workflow

1. Checkout source code from GitHub.
2. Verify Docker availability.
3. Build the Docker image.
4. Authenticate with Amazon ECR.
5. Push the image to ECR.
6. Verify ECS access.
7. Update ECS task definition and service configuration.
8. Deploy the application to EKS using Helm.
9. Verify the Kubernetes Deployment rollout.

### Jenkins Configuration Requirements

Before running the pipeline:

1. Configure a Jenkins credential with the ID `aws-ecr-credentials`, containing AWS access key ID and secret access key.
2. Ensure the Jenkins build agent has Docker, AWS CLI, kubectl, and Helm installed.
3. Grant the Jenkins AWS identity the required ECR, ECS, and EKS permissions.
4. Configure EKS access so the Jenkins AWS identity is authorized to access the cluster.
5. Update `ECR_REGISTRY` in the `Jenkinsfile` if using a different AWS account or region.
6. Ensure the configured cluster, ECS resources, ECR repository, and Helm release names match your environment.

The pipeline uses the Jenkins build number as the Docker image tag.

The EKS deployment stage uses Helm and verifies the Kubernetes Deployment rollout.

---

## 7. Important Configuration and Security Notes

- Never commit AWS credentials, access keys, or secrets.
- Do not commit `terraform.tfvars`, `backend.hcl`, Terraform state files, or other environment-specific sensitive files.
- The example Terraform configuration files contain placeholders. Update them before use.
- The EKS configuration contains a placeholder for the public API access CIDR. Replace it before creating a cluster.
- Terraform and eksctl manage different infrastructure components in this project.
- Review AWS resource costs before provisioning infrastructure.
- Clean up only resources you own and understand. Avoid deleting shared or production infrastructure.

---

## Project Status

The project brings together containerization, AWS infrastructure provisioning, Kubernetes deployments, Helm packaging, and Jenkins CI/CD automation.

It provides a practical foundation for learning and demonstrating cloud and DevOps engineering workflows.

---

**Repository:** [Sourabh10tiwari/cloud-operations-dashboard](https://github.com/Sourabh10tiwari/cloud-operations-dashboard)
