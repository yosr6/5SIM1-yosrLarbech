// ============================================================
// Jenkinsfile – Pipeline CI/CD – Projet DevOps ESPRIT
// Docker Hub : yosrlarbech
// Étapes obligatoires (mi-validation) :
//   1. Checkout
//   2. Build (Maven)
//   3. Tests
//   4. Docker Build
//   5. Docker Push → Docker Hub
// + Bonus : SonarQube, déploiement docker-compose
// ============================================================

pipeline {
    agent any

    environment {
        // ── Docker Hub ──────────────────────────────────────
        DOCKER_HUB_USER      = 'yosrlarbech'
        // Convention : nomprenom_classe_nomProjet
        DOCKER_IMAGE         = 'yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets'
        IMAGE_TAG            = "${BUILD_NUMBER}"
        DOCKER_CREDENTIALS_ID = 'docker-hub-credentials'

        // ── SonarQube ───────────────────────────────────────
        SONAR_HOST  = 'http://localhost:9000'
        SONAR_TOKEN = credentials('sonar-token')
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
                sh 'echo "Branch: $(git rev-parse --abbrev-ref HEAD)"'
                sh 'echo "Commit: $(git rev-parse --short HEAD)"'
            }
        }

        // ══════════════════════════════════════════════════
        // ÉTAPE 2 – Build (Maven)
        // ══════════════════════════════════════════════════
        stage('Build') {
            steps {
                echo '➤ ÉTAPE 2 – Build : mvn clean install package'
                dir('backend') {
                    sh 'mvn clean install -DskipTests -B'
                    sh 'mvn package -DskipTests -B'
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
                    sh 'mvn test -B'
                }
            }
            post {
                always {
                    junit allowEmptyResults: true,
                          testResults: 'backend/target/surefire-reports/*.xml'
                }
                success { echo '✅ Tests passés' }
                failure { echo '⚠️ Certains tests ont échoué – voir rapport' }
            }
        }

        // ══════════════════════════════════════════════════
        // BONUS – Analyse SonarQube
        // ══════════════════════════════════════════════════
        stage('SonarQube') {
            steps {
                echo '➤ BONUS – Analyse qualité SonarQube'
                dir('backend') {
                    sh """
                        mvn sonar:sonar \\
                          -Dsonar.projectKey=AppGestionDesProjets \\
                          -Dsonar.projectName=AppGestionDesProjets \\
                          -Dsonar.host.url=${SONAR_HOST} \\
                          -Dsonar.token=${SONAR_TOKEN} \\
                          -B
                    """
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
                sh "docker build -t ${DOCKER_IMAGE}:${IMAGE_TAG} -t ${DOCKER_IMAGE}:latest ./backend"
                sh "docker images | grep yosrlarbech"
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
                    sh 'echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin'
                    sh "docker push ${DOCKER_IMAGE}:${IMAGE_TAG}"
                    sh "docker push ${DOCKER_IMAGE}:latest"
                    sh 'docker logout'
                }
                echo "✅ Image publiée : https://hub.docker.com/r/yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets"
            }
        }

        // ══════════════════════════════════════════════════
        // BONUS – Deploy docker-compose
        // ══════════════════════════════════════════════════
        stage('Deploy') {
            steps {
                echo '➤ BONUS – Déploiement docker-compose'
                sh 'docker-compose down --remove-orphans || true'
                sh 'docker-compose up -d'
                sh 'docker-compose ps'
                echo '✅ Application déployée – http://localhost:8080/entreprise/all'
            }
        }

    } // end stages

    post {
        success {
            echo """
✅ Pipeline RÉUSSI – Build #${BUILD_NUMBER}
Image Docker Hub : yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets:${IMAGE_TAG}
Backend  : http://localhost:8080/entreprise/all
SonarQube: http://localhost:9000
Grafana  : http://localhost:3000  (admin/admin)
            """
        }
        failure {
            echo "❌ Pipeline ÉCHOUÉ – Build #${BUILD_NUMBER} – Vérifiez les logs Jenkins."
        }
        always {
            cleanWs()
        }
    }
}
