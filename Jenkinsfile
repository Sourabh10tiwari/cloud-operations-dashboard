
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
                sh 'docker build -t cloud-operations-dashboard:${BUILD_NUMBER} .'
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
                        aws ecr get-login-password --region "$AWS_REGION" |
                        docker login --username AWS --password-stdin "$ECR_REGISTRY"

                        docker tag cloud-operations-dashboard:${BUILD_NUMBER} \
                            "$ECR_REGISTRY/$ECR_REPOSITORY:jenkins-${BUILD_NUMBER}"

                        docker push "$ECR_REGISTRY/$ECR_REPOSITORY:jenkins-${BUILD_NUMBER}"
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

                        echo "Checking current ECS desired count..."

                        CURRENT_DESIRED_COUNT=$(aws ecs describe-services \
                            --cluster "$ECS_CLUSTER" \
                            --services "$ECS_SERVICE" \
                            --region "$AWS_REGION" \
                            --query 'services[0].desiredCount' \
                            --output text)

                        echo "Current desired count: $CURRENT_DESIRED_COUNT"

                        if [ "$CURRENT_DESIRED_COUNT" != "0" ]; then
                            echo "Deployment stopped: expected desired count 0."
                            exit 1
                        fi

                        echo "Retrieving existing task definition..."

                        aws ecs describe-task-definition \
                            --task-definition "$ECS_TASK_FAMILY" \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition' \
                            --output json > task-definition.json

                        echo "Preparing updated task definition..."

                        python3 jenkins/deploy-to-ecs.py

                        echo "Registering new ECS task definition revision..."

                        NEW_TASK_DEFINITION_ARN=$(aws ecs register-task-definition \
                            --cli-input-json file://new-task-definition.json \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition.taskDefinitionArn' \
                            --output text)

                        echo "Registered: $NEW_TASK_DEFINITION_ARN"

                        echo "Updating existing ECS service..."

                        aws ecs update-service \
                            --cluster "$ECS_CLUSTER" \
                            --service "$ECS_SERVICE" \
                            --task-definition "$NEW_TASK_DEFINITION_ARN" \
                            --region "$AWS_REGION" \
                            --query 'service.{Status:status,DesiredCount:desiredCount,TaskDefinition:taskDefinition}'

                        echo "ECS service update completed."
                    '''
                }
            }
        }
    }
}
