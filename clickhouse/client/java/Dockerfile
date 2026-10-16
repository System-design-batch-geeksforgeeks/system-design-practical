FROM maven:3.9.9-eclipse-temurin-17
WORKDIR /app
COPY pom.xml .
RUN mvn -q -B -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -q -B -DskipTests package
ENTRYPOINT ["java", "-cp", "/app/target/clickhouse-lecture-client.jar"]
CMD ["lecture.clickhouse.SqlWalkthrough"]
