# Multistage Dockerfile for a Spring Boot Maven application
# Build stage
FROM maven:3.9.4-eclipse-temurin-21 AS build
WORKDIR /app
# Copy Maven files first for better caching
COPY pom.xml ./
COPY src ./src
# Build the application (skip tests to speed up image builds by default)
RUN mvn -B -DskipTests package

# Runtime stage
FROM eclipse-temurin:21-jre-jammy
WORKDIR /app
# Copy the fat jar from the build stage
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
