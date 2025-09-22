# ---------- Build stage ----------
FROM maven:3.9.6-eclipse-temurin-21 AS builder
WORKDIR /app

# Install git so we can clone inside the container
RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*

# Clone your backend repo
RUN git clone https://github.com/DivyaDharaniReddy/backend-lib.git .

# Build the Spring Boot JAR (cache Maven dependencies for faster rebuilds)
RUN --mount=type=cache,target=/root/.m2 mvn clean package -DskipTests

# ---------- Run stage ----------
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Copy jar from builder stage
COPY --from=builder /app/target/*.jar app.jar

# Expose backend port (change if your app uses a different port)
EXPOSE 8081

# Optional JVM opts (tunable via docker-compose)
ENV JAVA_OPTS=""

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
