# =========================================
# Dockerfile - Render.com pe website live karne ke liye
# Tomcat 10 + Java 21 ke andar PetHome ko ROOT app bana ke chalata hai
# =========================================
FROM tomcat:10.1-jre21-temurin

# Tomcat ke default example apps hatana
RUN rm -rf /usr/local/tomcat/webapps/*

# Project ko ROOT app bana ke copy karna (link seedha https://xyz.onrender.com/ pe khulega)
COPY . /usr/local/tomcat/webapps/ROOT/

# Online database khaali ho to pehli baar tables + sample data yahin se banenge
ENV DB_SETUP_FILE=/usr/local/tomcat/webapps/ROOT/WEB-INF/database.sql
RUN mv /usr/local/tomcat/webapps/ROOT/database.sql /usr/local/tomcat/webapps/ROOT/WEB-INF/database.sql \
 && mkdir -p /usr/local/tomcat/webapps/ROOT/uploads

EXPOSE 8080
CMD ["catalina.sh", "run"]
