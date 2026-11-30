pipeline {
    agent any

    environment {
        AWS_REGION = 'ap-southeast-2'
        ECR_REGISTRY = '594559484710.dkr.ecr.ap-southeast-2.amazonaws.com'
        ECR_REPOSITORY = 'cloud-operations-dashboard'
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
                            --task-definition cloudops-dashboard-task \
                            --region "$AWS_REGION" \
                            --query 'taskDefinition.{Family:family,Revision:revision}'
                    '''
                }
            }
        }
    }
}