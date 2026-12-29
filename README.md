# Cloud Operations Dashboard

A containerized Flask application with Docker, AWS infrastructure provisioning, Kubernetes deployment, Helm packaging, and Jenkins CI/CD automation.

## Architecture

- **Application:** Python Flask dashboard exposing `/`, `/health`, and `/api/status`.
- **Containerization:** Docker image built using a non-root application user.
- **Container registry:** Amazon ECR.
- **AWS container platform:** Amazon ECS on Fargate. Terraform manages the ECS cluster, task definition, service, security group, ECR repository, and IAM roles.
- **Kubernetes:** Local Kubernetes testing with kind; EKS cluster provisioning through `eksctl`.
- **Kubernetes deployment:** Helm chart deploys the dashboard to EKS.
- **CI/CD:** Jenkins builds the Docker image, pushes it to ECR, and performs ECS and EKS deployment steps.

**Infrastructure ownership:** Terraform does not create the VPC, subnets, or EKS cluster. The ECS Terraform configuration uses an existing VPC and subnet IDs supplied through variables. The EKS cluster is provisioned separately using `eks-cluster.yaml` and `eksctl`.

## Prerequisites
Install and configure the tools required for the part of the project you want to run:
- Git
- Docker and Docker Compose
- AWS CLI with appropriate AWS credentials
- Terraform
- kubectl
- Helm
- eksctl (for EKS cluster provisioning)
- Jenkins with Docker CLI, AWS CLI, kubectl, and Helm available to its build agent
You also need an AWS account and permissions to create and manage the relevant AWS resources.
Run locally
Clone the repository:
git clone https://github.com/Sourabh10tiwari/cloud-operations-dashboard.git
cd cloud-operations-dashboard


Build and run the application:
docker build -t cloud-operations-dashboard .
docker run --rm -p 5000:5000 cloud-operations-dashboard


Open http://localhost:5000 and check the health endpoint:
curl http://localhost:5000/health


Alternatively, use Docker Compose:
docker compose up --build


## Provision AWS resources with Terraform
Terraform provisions the ECR repository, ECS resources, and IAM roles.
1. Create an S3 bucket for the Terraform remote state. The bucket must exist before Terraform initialization.
2. Copy the example configuration files:
cp terraform/backend.hcl.example terraform/backend.hcl
cp terraform/terraform.tfvars.example terraform/terraform.tfvars


3. Edit both files with your own S3 backend settings, AWS region, existing VPC ID, subnet IDs, image tag, and allowed IP address.
4. Initialize, review, and apply:
terraform -chdir=terraform init -backend-config=backend.hcl
terraform -chdir=terraform validate
terraform -chdir=terraform plan
terraform -chdir=terraform apply


The ECS service is configured with a desired task count of 0. This keeps ECS tasks stopped unless you intentionally change the desired count. The Jenkins pipeline updates the ECS task definition/service configuration but does not start ECS tasks while the desired count remains zero.
Provision EKS with eksctl
EKS is managed separately from the Terraform configuration.

Before creating a new cluster, edit eks-cluster.yaml:
- Set publicAccessCIDRs to your own public IP in CIDR format, such as YOUR_PUBLIC_IP/32.
- Review the AWS region, cluster name, Kubernetes version, node instance type, and node count.
- Confirm the expected AWS costs and permissions.
Create the cluster:
eksctl create cluster -f eks-cluster.yaml


Configure kubectl:
aws eks update-kubeconfig \
  --region ap-southeast-2 \
  --name cloudops-eks

kubectl get nodes


Do not run the cluster creation command against an existing or shared cluster without first checking its ownership and configuration.
Deploy the application to EKS with Helm
Ensure the application image exists in ECR and that the EKS worker nodes can pull it.

Example:
helm upgrade --install cloudops-dashboard-helm \
  ./helm/cloudops-dashboard \
  --namespace default \
  --set image.repository=YOUR_AWS_ACCOUNT_ID.dkr.ecr.ap-southeast-2.amazonaws.com/cloud-operations-dashboard \
  --set image.tag=YOUR_IMAGE_TAG \
  --wait \
  --timeout 5m


Check the deployment:
kubectl get deployments
kubectl get pods
kubectl get services


The Helm chart includes templates for the application Deployment, Service, ConfigMap, ServiceAccount, Ingress, HTTPRoute, and HorizontalPodAutoscaler. Review values.yaml and the templates to understand which resources are enabled and their configuration.
Jenkins CI/CD
The root Jenkinsfile contains the pipeline for building and pushing the Docker image and deploying to ECS and EKS.

## Before running it:
1. Configure a Jenkins credential with ID aws-ecr-credentials using AWS access key ID and secret access key.
2. Ensure the Jenkins agent has Docker, AWS CLI, kubectl, and Helm installed and configured.
3. Give the AWS identity the required ECR, ECS, and EKS permissions.
4. Configure EKS access so the Jenkins AWS identity is authorized to access the cluster.
5. Update ECR_REGISTRY in the Jenkinsfile to your own AWS account ID and region if using another AWS account.
6. Confirm the configured EKS cluster, ECS resources, ECR repository, and Helm release names match your environment.
The pipeline uses the Jenkins build number as the image tag. The EKS stage deploys the image using Helm and checks the Kubernetes Deployment rollout.
Important configuration notes
- Do not commit terraform.tfvars, backend.hcl, Terraform state files, AWS credentials, or other secrets.
- The example Terraform files contain placeholders and must be configured for your AWS environment.
- eks-cluster.yaml also contains a placeholder for the public IP allowlist; replace it before creating a cluster.
- Terraform and eksctl manage different infrastructure components in this project. Do not assume terraform apply creates the EKS cluster.
- Review AWS resource costs before provisioning. Clean up only resources you own and understand; avoid deleting shared or production infrastructure.


## Repository structure

```text
.
├── app.py
├── Dockerfile
├── compose.yaml
├── requirements.txt
├── Jenkinsfile
├── Jenkinsfile.eks
├── eks-cluster.yaml
├── kubernetes/
├── helm/
│   └── cloudops-dashboard/
├── jenkins/
└── terraform/
    ├── main.tf
    ├── backend.hcl.example
    ├── terraform.tfvars.example
    └── modules/
        ├── ecr/
        ├── ecs/
        └── iam/
