# ============================================================
# Dockerfile – Backend Spring Boot
# Build multi-stage : compil Maven puis image JRE légère
# ============================================================

# ---- Stage 1 : Build avec Maven ----
FROM maven:3.9.6-eclipse-temurin-17 AS builder
WORKDIR /app

# Copie uniquement le pom.xml en premier (cache des dépendances Maven)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copie du code source
COPY src ./src

# Build sans tests (les tests sont gérés par Jenkins)
RUN mvn clean package -DskipTests -B

# ---- Stage 2 : Image d'exécution légère ----
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Métadonnées
LABEL maintainer="ESPRIT DevOps"
LABEL project="AppGestionDesProjets"
LABEL version="1.0.0"

# Copie du JAR construit
COPY --from=builder /app/target/backend-1.0.0.jar app.jar

# Variables d'environnement (surchargées par docker-compose ou Kubernetes)
ENV MYSQL_HOST=mysql
ENV MYSQL_PORT=3306
ENV MYSQL_DB=test_db
ENV MYSQL_USER=root
ENV MYSQL_PASSWORD=root

# Port exposé par Spring Boot
EXPOSE 8080

# Healthcheck
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD wget -qO- http://localhost:8080/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
