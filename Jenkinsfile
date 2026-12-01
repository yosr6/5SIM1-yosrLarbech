// ============================================================
// Jenkinsfile – Pipeline CI/CD – Projet DevOps ESPRIT
// Docker Hub : yosrlarbech
// Étapes obligatoires (mi-validation) :
//   1. Checkout
//   2. Build (Maven)
//   3. Tests
//   4. Docker Build
//   5. Docker Push → Docker Hub
// + Bonus (activables par paramètre) : SonarQube, Deploy
// Compatible Jenkins Ubuntu (VMware) ET Jenkins Windows
// ============================================================

def runCmd(String unixCmd, String winCmd = null) {
    if (isUnix()) {
        sh unixCmd
    } else {
        bat(winCmd ?: unixCmd)
    }
}

pipeline {
    agent any

    parameters {
        booleanParam(
            name: 'RUN_SONAR',
            defaultValue: false,
            description: 'Lancer l\'analyse SonarQube (nécessite SonarQube démarré et credential sonar-token)'
        )
        booleanParam(
            name: 'RUN_DEPLOY',
            defaultValue: false,
            description: 'Déployer la stack complète avec Docker Compose après le push'
        )
    }

    environment {
        DOCKER_HUB_USER       = 'yosrlarbech'
        DOCKER_IMAGE          = 'yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets'
        IMAGE_TAG             = "${BUILD_NUMBER}"
        DOCKER_CREDENTIALS_ID = 'docker-hub-credentials'
        SONAR_HOST            = 'http://localhost:9000'
    }

    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 30, unit: 'MINUTES')
    }

    triggers {
        githubPush()
    }

    stages {

        // ══════════════════════════════════════════════════
        // ÉTAPE 1 – Checkout
        // ══════════════════════════════════════════════════
        stage('Checkout') {
            steps {
                echo '➤ ÉTAPE 1 – Checkout : récupération du code depuis GitHub'
                checkout scm
                script {
                    runCmd('git rev-parse --short HEAD', 'git rev-parse --short HEAD')
                }
            }
        }

        // ══════════════════════════════════════════════════
        // ÉTAPE 2 – Build (Maven)
        // ══════════════════════════════════════════════════
        stage('Build') {
            steps {
                echo '➤ ÉTAPE 2 – Build : mvn clean install package'
                dir('backend') {
                    script {
                        runCmd('mvn clean install -DskipTests -B')
                        runCmd('mvn package -DskipTests -B')
                    }
                }
            }
            post {
                success {
                    archiveArtifacts artifacts: 'backend/target/*.jar',
                                     fingerprint: true,
                                     allowEmptyArchive: true
                    echo '✅ Build réussi – JAR archivé'
                }
            }
        }

        // ══════════════════════════════════════════════════
        // ÉTAPE 3 – Tests
        // ══════════════════════════════════════════════════
        stage('Tests') {
            steps {
                echo '➤ ÉTAPE 3 – Tests unitaires'
                dir('backend') {
                    script {
                        runCmd('mvn test -B')
                    }
                }
            }
            post {
                always {
                    junit allowEmptyResults: true,
                          testResults: 'backend/target/surefire-reports/*.xml'
                }
            }
        }

        // ══════════════════════════════════════════════════
        // BONUS – Analyse SonarQube
        // ══════════════════════════════════════════════════
        stage('SonarQube') {
            when {
                expression { params.RUN_SONAR == true }
            }
            steps {
                echo '➤ BONUS – Analyse qualité SonarQube'
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    dir('backend') {
                        script {
                            runCmd(
                                "mvn sonar:sonar -Dsonar.projectKey=AppGestionDesProjets -Dsonar.projectName=AppGestionDesProjets -Dsonar.host.url=${SONAR_HOST} -Dsonar.token=\$SONAR_TOKEN -B",
                                "mvn sonar:sonar -Dsonar.projectKey=AppGestionDesProjets -Dsonar.projectName=AppGestionDesProjets -Dsonar.host.url=${SONAR_HOST} -Dsonar.token=%SONAR_TOKEN% -B"
                            )
                        }
                    }
                }
                echo '✅ Rapport SonarQube disponible sur http://localhost:9000'
            }
        }

        // ══════════════════════════════════════════════════
        // ÉTAPE 4 – Docker Build
        // ══════════════════════════════════════════════════
        stage('Docker Build') {
            steps {
                echo '➤ ÉTAPE 4 – Docker Build'
                script {
                    runCmd("docker build -t ${DOCKER_IMAGE}:${IMAGE_TAG} -t ${DOCKER_IMAGE}:latest ./backend")
                    runCmd("docker images ${DOCKER_IMAGE}")
                }
                echo "✅ Image construite : ${DOCKER_IMAGE}:${IMAGE_TAG}"
            }
        }

        // ══════════════════════════════════════════════════
        // ÉTAPE 5 – Docker Push → Docker Hub (yosrlarbech)
        // ══════════════════════════════════════════════════
        stage('Docker Push') {
            steps {
                echo '➤ ÉTAPE 5 – Docker Push vers hub.docker.com/u/yosrlarbech'
                withCredentials([usernamePassword(
                    credentialsId: "${DOCKER_CREDENTIALS_ID}",
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    script {
                        runCmd(
                            'echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin',
                            'powershell -NoProfile -Command "$env:DOCKER_PASS | docker login -u $env:DOCKER_USER --password-stdin"'
                        )
                        runCmd("docker push ${DOCKER_IMAGE}:${IMAGE_TAG}")
                        runCmd("docker push ${DOCKER_IMAGE}:latest")
                        runCmd('docker logout')
                    }
                }
                echo "✅ Image publiée : https://hub.docker.com/r/yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets"
            }
        }

        // ══════════════════════════════════════════════════
        // BONUS – Deploy docker-compose
        // ══════════════════════════════════════════════════
        stage('Deploy') {
            when {
                expression { params.RUN_DEPLOY == true }
            }
            steps {
                echo '➤ BONUS – Déploiement docker-compose'
                script {
                    runCmd(
                        '(docker compose version >/dev/null 2>&1 && docker compose down --remove-orphans || docker-compose down --remove-orphans) || true',
                        'docker compose down --remove-orphans || docker-compose down --remove-orphans || exit /b 0'
                    )
                    runCmd(
                        'docker compose up -d || docker-compose up -d',
                        'docker compose up -d || docker-compose up -d'
                    )
                    runCmd(
                        'docker compose ps || docker-compose ps',
                        'docker compose ps || docker-compose ps'
                    )
                }
                echo '✅ Application déployée – http://localhost:8080/entreprise/all'
            }
        }

    }

    post {
        success {
            echo "✅ Pipeline RÉUSSI – Build #${BUILD_NUMBER} | Image : ${DOCKER_IMAGE}:${IMAGE_TAG}"
        }
        failure {
            echo "❌ Pipeline ÉCHOUÉ – Build #${BUILD_NUMBER} – Vérifiez les logs Jenkins."
        }
        always {
            cleanWs()
        }
    }
}
