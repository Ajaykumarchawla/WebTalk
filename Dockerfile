# Use a base image with Java (you can choose JDK 17 if using Spring Boot 3)
FROM eclipse-temurin:17-jdk-jammy as builder

# Set working directory inside container
WORKDIR /app

# Copy Maven wrapper and pom.xml
COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN chmod +x mvnw

# Pre-fetch dependencies
RUN #./mvnw dependency:go-offline -B
RUN ./mvnw package -DskipTests -X

# Copy the actual source code
COPY src ./src

# Package the application (skip tests for prod)
RUN ./mvnw package -DskipTests

# ---- PRODUCTION STAGE ----
FROM eclipse-temurin:17-jre-jammy

WORKDIR /app

# Copy the built jar from the builder stage
COPY --from=builder /app/target/*.jar app.jar

# Expose port (change if your app uses a different one)
EXPOSE 8080

# Run the app
ENTRYPOINT ["java", "-jar", "app.jar"]
