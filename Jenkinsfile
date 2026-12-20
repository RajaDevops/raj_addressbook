
pipeline {

    agent {
        label 'linux-slave'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        GIT_URL = 'https://github.com/RajaDevops/raj_addressbook.git'
        GIT_BRANCH = 'main'

        IMAGE_NAME = 'dnvsraja/raj_addressbookv1'
        CONTAINER_NAME = 'raj_addressbook'

        HOST_PORT = '50001'
        CONTAINER_PORT = '8080'
    }

    stages {

        // Stage 1: Detect OS and Install Git and Docker
        stage('Install Tools') {
            steps {
                sh '''
                    set -e

                    echo "Detecting Linux operating system..."

                    if [ -f /etc/os-release ]; then
                        . /etc/os-release
                        echo "OS Name: $NAME"
                        echo "OS Version: $VERSION_ID"
                        echo "OS ID: $ID"
                    else
                        echo "Cannot identify Linux OS"
                        exit 1
                    fi

                    echo "Installing Git and Docker..."

                    if command -v apt-get >/dev/null 2>&1; then

                        echo "Ubuntu/Debian detected"

                        sudo apt-get update
                        sudo apt-get install -y git docker.io

                    elif command -v dnf >/dev/null 2>&1; then

                        echo "DNF based Linux detected"

                        sudo dnf install -y git docker

                    elif command -v yum >/dev/null 2>&1; then

                        echo "YUM based Linux detected"

                        sudo yum install -y git docker

                    else
                        echo "Unsupported Linux OS"
                        exit 1
                    fi

                    echo "Enabling Docker service..."

                    sudo systemctl enable --now docker

                    echo "Verifying installations..."

                    git --version
                    sudo docker --version
                    sudo docker info
                '''
            }
        }

        // Stage 2: Git Checkout
        stage('Git Checkout') {
            steps {
                echo "Checking out GitHub repository..."

                deleteDir()

                git branch: "${GIT_BRANCH}",
                    url: "${GIT_URL}"

                sh '''
                    echo "Git checkout successful"
                    git branch
                    git log -1
                    ls -la
                '''
            }
        }

        // Stage 3: Generate Docker Image Version
        stage('Generate Version') {
            steps {
                script {
                    env.IMAGE_VERSION =
                        "v${env.BUILD_NUMBER.toInteger() + 2}"

                    echo "Docker Image: ${IMAGE_NAME}:${IMAGE_VERSION}"
                }
            }
        }

        // Stage 4: Build Docker Image
        stage('Docker Build') {
            steps {
                sh '''
                    set -e

                    echo "Building Docker image..."

                    sudo docker build \
                        -t ${IMAGE_NAME}:${IMAGE_VERSION} .

                    echo "Docker image created successfully"

                    sudo docker images
                '''
            }
        }

        // Stage 5: Stop Existing Container
        stage('Stop Old Container') {
            steps {
                sh '''
                    echo "Stopping existing container..."

                    sudo docker rm -f ${CONTAINER_NAME} || true
                '''
            }
        }

        // Stage 6: Run New Container
        stage('Run Docker Container') {
            steps {
                sh '''
                    set -e

                    echo "Starting new container..."

                    sudo docker run -d \
                        --name ${CONTAINER_NAME} \
                        --restart unless-stopped \
                        -p ${HOST_PORT}:${CONTAINER_PORT} \
                        ${IMAGE_NAME}:${IMAGE_VERSION}

                    sleep 5

                    sudo docker ps
                '''
            }
        }

        // Stage 7: Verify Deployment
        stage('Verify Deployment') {
            steps {
                sh '''
                    set -e

                    echo "Checking container status..."

                    sudo docker inspect \
                        --format='{{.State.Status}}' \
                        ${CONTAINER_NAME}

                    echo "Checking port mapping..."

                    sudo docker port ${CONTAINER_NAME}

                    echo "Deployment completed successfully!"
                '''
            }
        }
    }

    post {

        success {
            echo "SUCCESS: Docker image ${IMAGE_NAME}:${IMAGE_VERSION} deployed."
        }

        failure {
            echo "ERROR: Docker build or deployment failed."
            echo "Please check Jenkins Console Output."
        }

        always {
            echo "Pipeline execution completed."
        }
    }
}
