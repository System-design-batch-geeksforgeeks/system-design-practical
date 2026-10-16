FROM maven:3.9.9-eclipse-temurin-17
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -q -B -DskipTests package
ENTRYPOINT ["java", "-jar", "/app/target/jenkins-lecture-client-1.0.jar"]
