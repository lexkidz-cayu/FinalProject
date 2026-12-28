# Stage 1: Build and test with Maven
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package

# Stage 2: Run the compiled JAR
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/hello-world-1.0-SNAPSHOT.jar app.jar
CMD ["java", "-cp", "app.jar", "com.bootcamp.HelloWorld"]
