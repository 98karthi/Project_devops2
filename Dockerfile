# ---------- Stage 1: Build WAR with Maven ----------
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copy pom first to leverage Docker layer caching for dependencies
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Copy source and build the WAR
COPY src ./src
RUN mvn -B clean package -DskipTests

# ---------- Stage 2: Deploy WAR into Tomcat ----------
FROM tomcat:10.1-jdk21-temurin

# Remove default Tomcat webapps so only our app is served
RUN rm -rf /usr/local/tomcat/webapps/*

# Deploy as ROOT.war so the app is available at http://host:8080/
# instead of http://host:8080/demo-app
COPY --from=build /app/target/demo-app.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
