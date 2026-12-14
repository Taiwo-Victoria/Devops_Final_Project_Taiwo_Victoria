def containerId = ''

pipeline {
    agent any

    environment {
        CONTAINER_ID   = ''
        DIR_PATH       = 'C:\\Users\\Taiwo_Victoria\\devops-project'
        SUM_PY_PATH    = 'C:\\Users\\Taiwo_Victoria\\devops-project\\sum.py'
        TEST_FILE_PATH = 'C:\\Users\\Taiwo_Victoria\\devops-project\\test_variables.txt'
        IMAGE_NAME     = 'sum-python-app'
        DOCKERHUB_USER = 'taiwovictoriakolawole'
    }

    stages {
        stage('Build') {
            steps {
                bat "docker build -t ${IMAGE_NAME} \"${DIR_PATH}\""
            }
        }

        stage('Run') {
            steps {
                script {
                    def output = bat(script: "@docker run -d ${IMAGE_NAME}", returnStdout: true).trim()
                    def lines = output.split('\n')
                    containerId = lines[-1].trim()
                    env.CONTAINER_ID = containerId
                    echo "Started container with ID: ${containerId}"
                }
            }
        }

        stage('Test') {
            steps {
                script {
                    def testLines = readFile(TEST_FILE_PATH).trim().split('\n')
                    for (line in testLines) {
                        def cleanLine = line.trim()
                        if (cleanLine == '') continue

                        def vars = cleanLine.split('\\s+')
                        def arg1 = vars[0]
                        def arg2 = vars[1]
                        def expectedSum = vars[2].toFloat()

                        def output = bat(
                            script: "@docker exec ${containerId} python /app/sum.py ${arg1} ${arg2}",
                            returnStdout: true
                        ).trim()
                        def result = output.split('\n')[-1].trim().toFloat()

                        if (result == expectedSum) {
                            echo "SUCCESS: ${arg1} + ${arg2} = ${result} (Expected: ${expectedSum})"
                        } else {
                            error "FAILURE: ${arg1} + ${arg2} returned ${result}, but expected ${expectedSum}"
                        }
                    }
                }
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    bat "docker login -u %DOCKER_USER% -p %DOCKER_PASS%"
                    bat "docker tag ${IMAGE_NAME} ${DOCKERHUB_USER}/${IMAGE_NAME}:latest"
                    bat "docker push ${DOCKERHUB_USER}/${IMAGE_NAME}:latest"
                }
            }
        }
    }

    post {
        always {
            script {
                if (containerId) {
                    bat "docker stop ${containerId}"
                    bat "docker rm ${containerId}"
                    echo "Cleaned up container: ${containerId}"
                }
            }
        }
    }
}