FROM docker.io/tomcat:jre21

COPY ./target/Hello-world.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
