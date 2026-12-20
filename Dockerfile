
# ==========================================
# STAGE 1: BUILD APPLICATION USING MAVEN
# ==========================================

FROM maven:3.8.4-openjdk-8 AS build

# Set working directory
WORKDIR /app

# Copy pom.xml
COPY pom.xml /app/pom.xml

# Download Maven dependencies
RUN mvn dependency:go-offline

# Copy source code
COPY src /app/src

# Compile and package application
RUN mvn clean package -DskipTests


# ==========================================
# STAGE 2: DEPLOY APPLICATION ON TOMCAT
# ==========================================

FROM tomcat:8.5.72-jdk8-openjdk-buster

# Set working directory
WORKDIR /usr/local/tomcat

# Copy WAR file from build stage
COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/

# Expose Tomcat port
EXPOSE 8080

# Start Tomcat
CMD ["catalina.sh", "run"]
