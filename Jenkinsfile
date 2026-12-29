pipeline {
    agent any

    environment {
        AWS_REGION = 'ap-southeast-2'
        ECR_REGISTRY = '594559484710.dkr.ecr.ap-southeast-2.amazonaws.com'
        ECR_REPOSITORY = 'cloud-operations-dashboard'

        ECS_CLUSTER = 'cloudops-ecs-cluster'
        ECS_SERVICE = 'cloudops-dashboard-service'
        ECS_TASK_FAMILY = 'cloudops-dashboard-task'
        ECS_CONTAINER_NAME = 'cloudops-dashboard'

        EKS_CLUSTER = 'cloudops-eks'
        K8S_NAMESPACE = 'default'
        HELM_RELEASE = 'cloudops-dashboard-helm'
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Source code checked out from GitHub'
            }
        }

        stage('Docker Version') {
            steps {
                sh 'docker --version'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    set -eu
                    docker build \
                        -t "$ECR_REPOSITORY:jenkins-${BUILD_NUMBER}" .
                '''
            }
        }

        stage('Push Image to ECR') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        set -eu

                        IMAGE_TAG="jenkins-${BUILD_NUMBER}"

                        aws ecr get-login-password \
                            --region "$AWS_REGION" |
                        docker login \
                            --username AWS \
                            --password-stdin "$ECR_REGISTRY"

                        docker tag \
                            "$ECR_REPOSITORY:$IMAGE_TAG" \
                            "$ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG"

                        docker push \
                            "$ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG"
                    '''
                }
            }
        }

        stage('ECS Access Verification') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        aws ecs describe-task-definition \
                            --task-definition "$ECS_TASK_FAMILY" \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition.{Family:family,Revision:revision}'
                    '''
                }
            }
        }

        stage('Deploy to ECS') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        set -eu

                        CURRENT_DESIRED_COUNT=$(aws ecs describe-services \
                            --cluster "$ECS_CLUSTER" \
                            --services "$ECS_SERVICE" \
                            --region "$AWS_REGION" \
                            --query 'services[0].desiredCount' \
                            --output text)

                        if [ "$CURRENT_DESIRED_COUNT" != "0" ]; then
                            echo "Deployment stopped: expected desired count 0."
                            exit 1
                        fi

                        aws ecs describe-task-definition \
                            --task-definition "$ECS_TASK_FAMILY" \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition' \
                            --output json > task-definition.json

                        python3 jenkins/deploy-to-ecs.py

                        NEW_TASK_DEFINITION_ARN=$(aws ecs register-task-definition \
                            --cli-input-json file://new-task-definition.json \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition.taskDefinitionArn' \
                            --output text)

                        aws ecs update-service \
                            --cluster "$ECS_CLUSTER" \
                            --service "$ECS_SERVICE" \
                            --task-definition "$NEW_TASK_DEFINITION_ARN" \
                            --region "$AWS_REGION"

                        echo "ECS service update completed."
                    '''
                }
            }
        }

        stage('Deploy to EKS') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        set -eu

                        IMAGE_TAG="jenkins-${BUILD_NUMBER}"

                        echo "Configuring EKS access..."

                        aws eks update-kubeconfig \
                            --region "$AWS_REGION" \
                            --name "$EKS_CLUSTER"

                        kubectl get nodes

                        echo "Deploying image $IMAGE_TAG to EKS..."

                        helm upgrade --install "$HELM_RELEASE" \
                            ./helm/cloudops-dashboard \
                            --namespace "$K8S_NAMESPACE" \
                            --set image.repository="$ECR_REGISTRY/$ECR_REPOSITORY" \
                            --set image.tag="$IMAGE_TAG" \
                            --wait \
                            --timeout 5m

                        echo "Verifying EKS rollout..."

                        kubectl rollout status \
                            deployment/"$HELM_RELEASE" \
                            --namespace "$K8S_NAMESPACE" \
                            --timeout=180s

                        kubectl get pods \
                            --namespace "$K8S_NAMESPACE"

                        echo "EKS deployment completed successfully."
                    '''
                }
            }
        }
    }
}
