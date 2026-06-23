# ---- Stage 1: build the executable jar ----
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Cache dependencies first (only re-downloads when pom.xml changes)
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

# Build the application
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# ---- Stage 2: lightweight runtime image ----
FROM eclipse-temurin:21-jre
WORKDIR /app

# Run as a non-root user
RUN useradd -ms /bin/bash appuser
USER appuser

COPY --from=build /app/target/user-auth-*.jar app.jar

EXPOSE 8080
ENV SPRING_PROFILES_ACTIVE=prod

# MaxRAMPercentage keeps the JVM within the container's memory limit
# (important on small/free hosting tiers like Render's 512 MB plan).
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]
