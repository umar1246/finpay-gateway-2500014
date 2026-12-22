pipeline {
    agent any

    environment {
        STUDENT_ID  = "2500014"
        PROJECT_KEY = "FinPay_2500014"
        SONAR_URL   = "http://localhost:9000"
        IMAGE_NAME  = "finpay-app-${STUDENT_ID}"
        CONTAINER   = "finpay-prod-${STUDENT_ID}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Validation') {
            steps {
                sh 'test -f config/gateway.json'
                sh 'python3 -m json.tool config/gateway.json > /dev/null'
                echo "gateway.json is valid JSON."
            }
        }

        stage('SonarQube Security Scan') {
            steps {
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh """
                        sonar-scanner \
                          -Dsonar.projectKey=${PROJECT_KEY} \
                          -Dsonar.sources=. \
                          -Dsonar.host.url=${SONAR_URL} \
                          -Dsonar.login=${SONAR_TOKEN}
                    """
                }
            }
        }

        stage('Quality Gate Enforcement') {
            steps {
                script {
                    withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                        sleep(5)
                        def qgStatus = sh(
                            script: """
                                curl -s -u ${SONAR_TOKEN}: "${SONAR_URL}/api/qualitygates/project_status?projectKey=${PROJECT_KEY}" \
                                | python3 -c "import sys, json; print(json.load(sys.stdin)['projectStatus']['status'])"
                            """,
                            returnStdout: true
                        ).trim()

                        echo "SonarQube Quality Gate Status: ${qgStatus}"
                        if (qgStatus != 'OK') {
                            error("Pipeline aborted! Quality Gate failed with status: ${qgStatus}")
                        }
                    }
                }
            }
        }

        stage('Docker Build & Deploy') {
            steps {
                sh "docker rm -f ${CONTAINER} || true"
                sh "docker build -t ${IMAGE_NAME}:latest ."
                sh "docker run -d --name ${CONTAINER} --restart unless-stopped -p 8082:80 ${IMAGE_NAME}:latest"
            }
        }
    }
}
