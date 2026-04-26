// ═══════════════════════════════════════════════════════════
// Jenkins CI/CD Pipeline — DevOps Capstone Project
// ═══════════════════════════════════════════════════════════
//
// Prerequisites:
//   - Jenkins Credentials: 'dockerhub-credentials' (Username/Password)
//   - Jenkins Credentials: 'app-server-ssh-key' (SSH Private Key)
//   - Docker installed on Jenkins agent
//   - NodeJS plugin installed on Jenkins

pipeline {
    agent any

    environment {
        DOCKER_IMAGE     = 'salistack/devops-capstone-app'
        DOCKER_TAG       = "${BUILD_NUMBER}"
        APP_SERVER_IP    = 'YOUR_APP_EC2_PUBLIC_IP'
        APP_SERVER_USER  = 'ubuntu'
        CONTAINER_NAME   = 'devops-capstone-app'
        CONTAINER_PORT   = '3000'
    }

    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }

    stages {

        // ── Stage 1: Checkout ───────────────────────────────
        stage('Checkout') {
            steps {
                echo '📥 Checking out source code from GitHub...'
                checkout scm
            }
        }

        // ── Stage 2: Install Dependencies ───────────────────
        stage('Install Dependencies') {
            steps {
                echo '📦 Installing Node.js dependencies...'
                sh 'npm ci'
            }
        }

        // ── Stage 3: Run Tests ──────────────────────────────
        stage('Run Tests') {
            steps {
                echo '🧪 Running Jest test suite...'
                sh 'npm test'
            }
            post {
                always {
                    echo '📊 Test stage completed'
                }
            }
        }

        // ── Stage 4: Build Docker Image ─────────────────────
        stage('Build Docker Image') {
            steps {
                echo "🐳 Building Docker image: ${DOCKER_IMAGE}:${DOCKER_TAG}"
                sh """
                    docker build -t ${DOCKER_IMAGE}:${DOCKER_TAG} .
                    docker tag ${DOCKER_IMAGE}:${DOCKER_TAG} ${DOCKER_IMAGE}:latest
                """
            }
        }

        // ── Stage 5: Push to Docker Hub ─────────────────────
        stage('Push to Docker Hub') {
            steps {
                echo '📤 Pushing Docker image to Docker Hub...'
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh """
                        echo \$DOCKER_PASS | docker login -u \$DOCKER_USER --password-stdin
                        docker push ${DOCKER_IMAGE}:${DOCKER_TAG}
                        docker push ${DOCKER_IMAGE}:latest
                        docker logout
                    """
                }
            }
        }

        // ── Stage 6: Deploy to EC2 ─────────────────────────
        stage('Deploy to EC2') {
            steps {
                echo "🚀 Deploying to App Server: ${APP_SERVER_IP}"
                sshagent(credentials: ['app-server-ssh-key']) {
                    sh """
                        ssh -o StrictHostKeyChecking=no ${APP_SERVER_USER}@${APP_SERVER_IP} << 'ENDSSH'
                            echo '--- Pulling latest image ---'
                            docker pull ${DOCKER_IMAGE}:latest

                            echo '--- Stopping old container ---'
                            docker stop ${CONTAINER_NAME} 2>/dev/null || true
                            docker rm ${CONTAINER_NAME} 2>/dev/null || true

                            echo '--- Starting new container ---'
                            docker run -d \\
                                --name ${CONTAINER_NAME} \\
                                --restart unless-stopped \\
                                -p ${CONTAINER_PORT}:3000 \\
                                -e NODE_ENV=production \\
                                -e APP_VERSION=${DOCKER_TAG} \\
                                ${DOCKER_IMAGE}:latest

                            echo '--- Verifying deployment ---'
                            sleep 5
                            curl -sf http://localhost:${CONTAINER_PORT}/health || exit 1
                            echo '--- Deployment successful! ---'
ENDSSH
                    """
                }
            }
        }
    }

    post {
        success {
            echo """
            ╔══════════════════════════════════════════╗
            ║  ✅ Pipeline completed successfully!     ║
            ║  Image: ${DOCKER_IMAGE}:${DOCKER_TAG}    ║
            ║  Deployed to: ${APP_SERVER_IP}           ║
            ╚══════════════════════════════════════════╝
            """
        }
        failure {
            echo '❌ Pipeline FAILED. Check the logs above for details.'
        }
        always {
            // Clean up local Docker images
            sh """
                docker rmi ${DOCKER_IMAGE}:${DOCKER_TAG} 2>/dev/null || true
                docker rmi ${DOCKER_IMAGE}:latest 2>/dev/null || true
            """
        }
    }
}
