#create jeninks pipeline
#1. Install tools maven, git, java on slave EC2 instance linux-slave.
#2. Set the JAVA_HOME on EC2 Instance
#3. Use git repo https://github.com/preethid/addressbook-v1.git
#4. Create jobs to do maven compile, code review, unit test, code code analysis, package"
pipeline {
    agent {
        label 'linux-slave'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        GIT_URL = 'https://github.com/preethid/addressbook-v1.git'
    }

    stages {

        // Stage 1: Install required tools
        stage('Install Tools') {
            steps {
                sh '''
                    set -e

                    echo "Installing required tools..."

                    if command -v dnf >/dev/null 2>&1; then
                        sudo dnf install -y git maven java-17-amazon-corretto-devel
                    elif command -v yum >/dev/null 2>&1; then
                        sudo yum install -y git maven java-17-amazon-corretto-devel
                    elif command -v apt-get >/dev/null 2>&1; then
                        sudo apt-get update
                        sudo apt-get install -y git maven openjdk-17-jdk
                    else
                        echo "Unsupported Linux package manager"
                        exit 1
                    fi

                    echo "Installed versions:"
                    git --version
                    mvn -version
                    java -version
                '''
            }
        }

        // Stage 2: Configure JAVA_HOME
        stage('Configure Java Home') {
            steps {
                script {
                    env.JAVA_HOME = sh(
                        script: '''
                            dirname $(dirname $(readlink -f $(which java)))
                        ''',
                        returnStdout: true
                    ).trim()

                    env.PATH = "${env.JAVA_HOME}/bin:${env.PATH}"
                }

                sh '''
                    echo "JAVA_HOME=$JAVA_HOME"
                    echo "PATH=$PATH"

                    java -version
                    mvn -version

                    # Persist JAVA_HOME for future login shells
                    echo "export JAVA_HOME=$JAVA_HOME" |
                        sudo tee /etc/profile.d/java.sh
                '''
            }
        }

        // Stage 3: Checkout source code
        stage('Git Checkout') {
            steps {
                git branch: 'main',
                    url: "${GIT_URL}"

                sh 'ls -la'
            }
        }

        // Stage 4: Maven compile
        stage('Maven Compile') {
            steps {
                sh '''
                    echo "Starting Maven compilation"
                    mvn clean compile
                '''
            }
        }

        // Stage 5: Manual code review
        stage('Code Review') {
            steps {
                script {
                    input(
                        message: 'Please review the source code and approve to continue.',
                        ok: 'Approve Code'
                    )
                }
            }
        }

        // Stage 6: Unit testing
        stage('Unit Test') {
            steps {
                sh '''
                    echo "Running unit tests"
                    mvn test
                '''
            }

            post {
                always {
                    junit allowEmptyResults: true,
                          testResults: '**/target/surefire-reports/*.xml'
                }
            }
        }

        // Stage 7: Static code analysis
        stage('Code Analysis') {
            steps {
                sh '''
                    echo "Running PMD code analysis"

                    mvn pmd:pmd
                '''
            }

            post {
                always {
                    archiveArtifacts(
                        artifacts: '**/target/site/pmd.html',
                        allowEmptyArchive: true
                    )
                }
            }
        }

        // Stage 8: Package application
        stage('Maven Package') {
            steps {
                sh '''
                    echo "Creating application package"

                    mvn package -DskipTests

                    echo "Generated artifacts:"
                    ls -lh target/
                '''
            }

            post {
                success {
                    archiveArtifacts(
                        artifacts: 'target/*.jar,target/*.war',
                        allowEmptyArchive: true
                    )
                }
            }
        }
    }

    post {
        success {
            echo 'BUILD SUCCESSFUL!'
            echo 'All pipeline stages completed.'
        }

        failure {
            echo 'BUILD FAILED! Please check the Jenkins console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
