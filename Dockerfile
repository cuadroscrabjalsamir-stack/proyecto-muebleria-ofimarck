# Etapa 1: compilacion del JAR con Maven y Java 17
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /workspace
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# Etapa 2: imagen de ejecucion minima
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S ofimarck && adduser -S ofimarck -G ofimarck \
    && mkdir -p /app/logs && chown -R ofimarck:ofimarck /app
COPY --from=build /workspace/target/sistema-muebleria-0.0.1-SNAPSHOT.jar /app/app.jar
USER ofimarck
EXPOSE 8080
ENV JAVA_OPTS="-XX:MaxRAMPercentage=75.0"
ENV SPRING_PROFILES_ACTIVE=production
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD wget -qO- "http://127.0.0.1:${PORT:-8080}/actuator/health" | grep -q '"status":"UP"' || exit 1
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
