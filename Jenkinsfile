pipeline {
    agent any

    tools {
        maven 'Maven3'      // Name must match a Maven install configured in Jenkins > Global Tool Configuration
        jdk 'JDK17'         // Name must match a JDK install configured in Jenkins
    }

    environment {
        DOCKER_REGISTRY   = 'docker.io/yourdockerhubuser'   // change to your registry/namespace
        IMAGE_NAME        = 'demo-app'
        IMAGE_TAG         = "${env.BUILD_NUMBER}"
        FULL_IMAGE        = "${DOCKER_REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG}"
        DOCKERHUB_CREDS   = credentials('dockerhub-credentials')   // Jenkins credential ID (username/password)
    }

    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build & Unit Test') {
            steps {
                sh 'mvn -B clean verify'
            }
            post {
                always {
                    junit '**/target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
                archiveArtifacts artifacts: 'target/*.war', fingerprint: true
            }
        }

        stage('Build Docker Image') {
            steps {
                sh "docker build -t ${FULL_IMAGE} -t ${DOCKER_REGISTRY}/${IMAGE_NAME}:latest ."
            }
        }

        stage('Push Docker Image') {
            steps {
                sh """
                    echo "${DOCKERHUB_CREDS_PSW}" | docker login -u "${DOCKERHUB_CREDS_USR}" --password-stdin
                    docker push ${FULL_IMAGE}
                    docker push ${DOCKER_REGISTRY}/${IMAGE_NAME}:latest
                """
            }
        }

        stage('Deploy') {
            steps {
                sh """
                    docker rm -f demo-app || true
                    docker run -d --name demo-app -p 8080:8080 ${FULL_IMAGE}
                """
            }
        }
    }

    post {
        success {
            echo "Build ${env.BUILD_NUMBER} deployed successfully: ${FULL_IMAGE}"
        }
        failure {
            echo "Build ${env.BUILD_NUMBER} failed."
        }
        always {
            sh 'docker logout || true'
        }
    }
}
