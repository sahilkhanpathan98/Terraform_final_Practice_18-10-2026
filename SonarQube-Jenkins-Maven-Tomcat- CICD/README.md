# Day 78-79: GitHub -> Jenkins -> Maven -> SonarQube -> Tomcat

This is a small Java Servlet web application for the Day 78-79 practical.

## Build locally (optional)
```bash
mvn clean verify
```
WAR output: `target/day78-79-sonar-tomcat.war`

## Jenkins one-time setup
1. Install/enable: Pipeline, Git, Credentials Binding, SonarQube Scanner for Jenkins.
2. Configure SonarQube under **Manage Jenkins -> System**:
   - Name: `sonar`
   - Server URL: `http://127.0.0.1:9000` (Jenkins and SonarQube are on the same EC2)
   - Server authentication token: select Jenkins Secret Text credential ID `sonartoken`.
3. Ensure the Jenkins SonarQube webhook endpoint can be reached by SonarQube:
   `http://54.197.30.72:8080/sonarqube-webhook/`
4. In SonarQube, open **Administration -> Configuration -> Webhooks** and add the URL above.
5. Create a Pipeline job:
   - Definition: Pipeline script from SCM
   - SCM: Git
   - Repository URL: your GitHub repository URL
   - Branch: `*/main` (change if your branch is `master`)
   - Script Path: `Jenkinsfile`
6. The Jenkinsfile polls GitHub every two minutes. After the one-time job setup, pushing code starts the pipeline automatically.

## Jenkins credentials
- `sonartoken`: Secret Text credential containing a SonarQube user token.
- `tomcat`: Username with password credential for Tomcat Manager Script API.
  The Tomcat user must have the `manager-script` role.

## Network
- Jenkins/SonarQube are on the same EC2 in this lab.
- Tomcat EC2 must allow inbound TCP 8080 from Jenkins EC2 private IP `172.31.28.125/32` (or preferably from a Jenkins security-group reference).
- Tomcat Manager must permit remote access from the Jenkins EC2.
- Do not put passwords or tokens in this repository or Jenkinsfile.

## Deployment result
After Quality Gate passes, the WAR is uploaded to Tomcat Manager:
`http://44.211.37.10:8080/day78-79/`

Health endpoint:
`http://44.211.37.10:8080/day78-79/health`

If your GitHub default branch is `master`, change the Jenkins job branch from `*/main` to `*/master`.
If your Tomcat public IP changes, update `TOMCAT_URL` in the Jenkinsfile and push the change.
