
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
        IMAGE_NAME = 'dnvsraja/raj_addressbook'
        CONTAINER_NAME = 'raj_addressbook'
        HOST_PORT = '50001'
        CONTAINER_PORT = '8080'
    }

    stages {

        // Stage 1: Install Git and Docker
        stage('Install Tools') {
            steps {
                sh '''
                    set -e

                    echo "Installing Git and Docker..."

                    if command -v apt-get >/dev/null 2>&1; then
                        sudo apt-get update
                        sudo apt-get install -y git curl docker.io

                    elif command -v dnf >/dev/null 2>&1; then
                        sudo dnf install -y git curl docker

                    elif command -v yum >/dev/null 2>&1; then
                        sudo yum install -y git curl docker

                    else
                        echo "Unsupported Linux OS"
                        exit 1
                    fi

                    sudo systemctl enable --now docker

                    git --version
                    docker --version
                '''
            }
        }

        // Stage 2: Git checkout
        stage('Git Checkout') {
            steps {
                git branch: 'main',
                    url: "${GIT_URL}"

                sh 'ls -la'
            }
        }

        // Stage 3: Generate Docker image version
        stage('Generate Version') {
            steps {
                script {
                    def versionFile = "${env.WORKSPACE}/.docker-version"

                    def currentVersion = sh(
                        script: """
                            if [ -f '${versionFile}' ]; then
                                cat '${versionFile}'
                            else
                                echo 0
                            fi
                        """,
                        returnStdout: true
                    ).trim()

                    if (!currentVersion.isInteger()) {
                        error("Invalid Docker image version in ${versionFile}: ${currentVersion}")
                    }

                    env.IMAGE_VERSION = "v${currentVersion.toInteger() + 1}"

                    echo "New Docker Image Version: ${env.IMAGE_VERSION}"
                }
            }
        }

        // Stage 4: Build Docker image
        stage('Docker Build') {
            steps {
                sh '''
                    set -e

                    echo "Building Docker Image..."

                    sudo docker build \
                        -t ${IMAGE_NAME}:${IMAGE_VERSION} .

                    sudo docker tag \
                        ${IMAGE_NAME}:${IMAGE_VERSION} \
                        ${IMAGE_NAME}:latest

                    sudo docker images
                '''
            }
        }

        // Stage 5: Stop old container
        stage('Stop Old Container') {
            steps {
                sh '''
                    echo "Stopping old application container..."

                    sudo docker rm -f ${CONTAINER_NAME} || true
                '''
            }
        }

        // Stage 6: Run new container
        stage('Run Docker Container') {
            steps {
                sh '''
                    set -e

                    echo "Starting new application container..."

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

        // Stage 7: Verify application
        stage('Verify Deployment') {
            steps {
                sh '''
                    set -e

                    echo "Checking application container..."

                    status="$(sudo docker inspect --format='{{.State.Status}}' ${CONTAINER_NAME})"
                    echo "Container status: ${status}"

                    if [ "${status}" != "running" ]; then
                        sudo docker logs ${CONTAINER_NAME}
                        exit 1
                    fi

                    for attempt in $(seq 1 12); do
                        if curl --fail --silent --show-error \
                            "http://127.0.0.1:${HOST_PORT}/" >/dev/null; then
                            echo "Application is reachable on port ${HOST_PORT}"
                            exit 0
                        fi

                        echo "Waiting for application (${attempt}/12)..."
                        sleep 5
                    done

                    sudo docker logs ${CONTAINER_NAME}
                    exit 1
                '''
            }
        }
    }

    post {
        success {
            script {
                writeFile(
                    file: '.docker-version',
                    text: "${env.IMAGE_VERSION.replace('v', '')}\n"
                )

                echo "SUCCESS: Docker image ${IMAGE_NAME}:${IMAGE_VERSION} deployed."
            }
        }

        failure {
            echo "Docker build/deployment failed. Check console output."
        }

        always {
            echo "Pipeline execution completed."
        }
    }
}
