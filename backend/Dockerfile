FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /workspace
COPY pom.xml .
COPY src ./src

RUN mvn -B -DskipTests package

FROM eclipse-temurin:21-jre

WORKDIR /app
RUN mkdir -p /app/uploads/diagnoses

COPY --from=build /workspace/target/*.jar /app/farmmind-backend.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/farmmind-backend.jar"]
