# Day 78–79: SonarQube + Jenkins + Maven + Tomcat – Complete CI/CD Notes

# 1. SonarQube kya hai?

SonarQube ek Code Quality aur Code Security Analysis Tool hai.

Iska kaam source code ko scan karke problems identify karna hai.

Ye check karta hai:

| Concept | Meaning |
|---|---|
| Bugs | Code mein errors jo application ko galat chala sakte hain |
| Vulnerabilities | Security weaknesses |
| Code Smells | Poor coding practices |
| Duplications | Same code baar-baar likha gaya hai |
| Code Coverage | Kitna code tests se cover hua |
| Security Hotspots | Aise code areas jinhe security review chahiye |

**Important:** SonarQube code ko automatically fix nahi karta. Ye problems identify karke report deta hai.

# 2. SonarQube kyun use karte hain?

Without SonarQube:
- Code build ho sakta hai, lekin usmein bugs ho sakte hain.
- Security problems miss ho sakti hain.
- Duplicate aur poorly written code reh sakta hai.

With SonarQube:
- Code quality check hoti hai.
- Security issues identify hote hain.
- Developer ko improvement report milti hai.
- Quality Gate ke through deployment control kar sakte hain.

# 3. SonarQube Architecture

SonarQube ke important components:

| Component | Kaam |
|---|---|
| SonarScanner | Source code scan karke analysis report bhejta hai |
| SonarQube Server | Analysis platform |
| Compute Engine | Submitted analysis report process karta hai |
| Database | Analysis data store karta hai |
| Quality Profile | Analysis ke rules define karta hai |
| Quality Gate | PASS/FAIL conditions define karta hai |
| Dashboard | Analysis results dikhata hai |

## Architecture Flow

```text
JENKINS SERVER
      |
      | SonarScanner
      v
SONARQUBE SERVER
      |
      v
QUALITY PROFILE
      |
      v
CODE ANALYSIS
      |
      v
COMPUTE ENGINE
      |
      v
DATABASE
      |
      v
QUALITY GATE
      |
      v
DASHBOARD
```

# 4. Quality Profile vs Quality Gate

| Quality Profile | Quality Gate |
|---|---|
| Rules define karta hai | Conditions define karta hai |
| Code kaise check hoga | Result PASS ya FAIL hoga |
| Bugs, Code Smells, Security Rules | Coverage, Bugs, Vulnerabilities etc. |
| Analysis rules | Deployment decision |

**Example:**

Quality Profile:
- Java coding rules
- Bug detection rules
- Security rules

Quality Gate:
- New Code par blocker issues allowed nahi
- New Code ki required coverage condition
- New Code par required duplication limit

Actual conditions project ke Quality Gate configuration par depend karti hain.

# 5. Humare Practical Project ka Architecture

Hum 3 separate EC2 servers use kar rahe hain.

| EC2 | Installed Tools | Purpose |
|---|---|---|
| EC2 1 | Java, Maven, Jenkins, SonarScanner for Jenkins plugin | CI/CD Pipeline |
| EC2 2 | SonarQube | Code Quality Analysis |
| EC2 3 | Java, Tomcat | Application Deployment |

## Complete Architecture Diagram

```mermaid
flowchart TB
    DEV["Developer"]
    GH[("GitHub Repository<br/>Java + pom.xml + Jenkinsfile")]

    DEV -->|"git push"| GH

    subgraph J["EC2 1 - JENKINS SERVER"]
      direction TB
      J1["Jenkins Pipeline"]
      J2["Git Checkout"]
      J3["Maven Build"]
      J4["WAR in target/"]
      J5["SonarScanner"]
      J6["Wait for Quality Gate"]
      J7["Deployment Stage"]
      J1 --> J2 --> J3 --> J4 --> J5 --> J6 --> J7
    end

    GH --> J2

    subgraph S["EC2 2 - SONARQUBE SERVER"]
      direction TB
      S1["SonarQube Server"]
      S2["Quality Profile"]
      S3["Code Analysis"]
      S4["Compute Engine"]
      S5[("Database")]
      S6["Quality Gate"]
      S7["Dashboard"]
      S1 --> S2 --> S3 --> S4 --> S5 --> S6 --> S7
    end

    J5 -->|"Analysis Report + Token"| S1
    S6 -.->|"Webhook Result"| J6

    subgraph T["EC2 3 - TOMCAT SERVER"]
      direction TB
      T1["SSH Connection"]
      T2["Receive WAR"]
      T3["Tomcat Deployment"]
      T4["Application Running"]
      T1 --> T2 --> T3 --> T4
    end

    J7 -->|"PASS: SSH + WAR Transfer"| T1
```

# 6. GitHub Repository

Developer apna project GitHub par upload karta hai.

Repository mein generally ye files hongi:

```text
employee-app/
│
├── src/
│   ├── main/
│   │   └── java/
│   └── test/
│
├── pom.xml
├── Jenkinsfile
└── README.md
```

| File/Folder | Purpose |
|---|---|
| src/main/java | Java source code |
| src/test | Test cases |
| pom.xml | Maven configuration |
| Jenkinsfile | Jenkins pipeline instructions |
| README.md | Project documentation |

# 7. Jenkins ka kaam

Jenkins GitHub se code checkout karta hai aur pipeline execute karta hai.

Jenkins ke andar:
1. GitHub checkout
2. Maven build
3. WAR generation
4. SonarQube analysis
5. Quality Gate wait
6. Deployment decision

## Jenkins Internal Flow

```mermaid
flowchart TB
    A["Jenkins Pipeline Start"]
    B["GitHub Checkout"]
    C["pom.xml Read"]
    D["mvn clean package"]
    E["Clean: Old target/ Delete"]
    F["Compile: .java to .class"]
    G["Test: Unit Tests"]
    H["Package: WAR Generate"]
    I[("target/application.war")]
    J["SonarScanner Run"]
    K["Report SonarQube ko Send"]
    L["waitForQualityGate"]
    M{"Quality Gate?"}
    N["PASS: Deployment"]
    O["FAIL: Pipeline Abort"]
    P["SSH to Tomcat"]
    Q["WAR Transfer"]
    R["Application Running"]

    A --> B --> C --> D --> E --> F --> G --> H --> I --> J --> K --> L --> M
    M -->|"PASS"| N
    M -->|"FAIL"| O
    N --> P --> Q --> R
```

# 8. Maven Build

Maven Java project ka Build Automation Tool hai.

Maven ka kaam:
- Dependencies download karna
- Java code compile karna
- Tests execute karna
- JAR/WAR package banana

## Command

```bash
mvn clean package
```

Ye ek hi terminal command hai, jisme 2 Maven goals hain:

**clean:** Previous build ka target folder remove karta hai.

**package:** Project ko compile, test aur package karke JAR/WAR generate karta hai.

Simplified flow:

```text
mvn clean package
        |
        v
      CLEAN
        |
        v
     VALIDATE
        |
        v
      COMPILE
        |
        v
       TEST
        |
        v
     PACKAGE
        |
        v
    target/
        |
        v
    WAR / JAR
```

Note:
- Actual lifecycle mein aur bhi intermediate phases hote hain.
- `pom.xml` mein `<packaging>war</packaging>` hone par WAR generate hota hai.
- Default packaging JAR hoti hai.
- `clean` source code aur pom.xml delete nahi karta.
- `mvn clean package` automatically SonarQube scan nahi karta.

# 9. WAR File kya hoti hai?

WAR ka full form Web Application Archive hai.

Java web application ko package karne ke liye WAR use hota hai.

Example:

```text
employee-app/
    |
    v
mvn clean package
    |
    v
target/
    |
    v
employee-app.war
```

Ye WAR file Jenkins se Tomcat server par transfer hoti hai.

**Important:** WAR Quality Gate se pehle generate ho sakti hai. Agar Quality Gate FAIL hota hai, toh WAR `target/` mein reh sakti hai, lekin deployment stage execute nahi hona chahiye.

# 10. SonarScanner kya hai?

SonarScanner Jenkins workspace mein project scan karta hai aur analysis report SonarQube Server ko bhejta hai.

Connection ke liye:
- SonarQube Server URL
- Authentication Token
- Project Key

Example:

```bash
mvn sonar:sonar -Dsonar.projectKey=employee-app
```

Jenkins pipeline mein:

```groovy
withSonarQubeEnv('SonarServer') {
    sh 'mvn sonar:sonar -Dsonar.projectKey=employee-app'
}
```

`SonarServer` Jenkins configuration mein registered SonarQube server ka exact name hona chahiye.

# 11. SonarQube Server ke andar kya hota hai?

```mermaid
flowchart TB
    A["Jenkins Scanner Report Receive"]
    B["SonarQube Server"]
    C["Project Identify - Project Key"]
    D["Quality Profile"]
    E["Configured Rules Apply"]
    F["Code Analysis Results"]
    G["Compute Engine"]
    H["Analysis Report Processing"]
    I[("Database - Analysis Data")]
    J["Quality Gate Conditions"]
    K{"Gate Result"}
    L["PASS"]
    M["FAIL"]
    N["SonarQube Dashboard"]
    O["Webhook to Jenkins"]

    A --> B --> C --> D --> E --> F --> G --> H --> I --> J --> K
    K --> L
    K --> M
    L --> N
    M --> N
    N --> O
```

Note: Ye conceptual learning flow hai. SonarQube ke internal processing aur database operations implementation ke hisaab se interact karte hain.

# 12. Jenkins aur SonarQube Connection

Ye sabse important connection hai.

**Jenkins se SonarQube:**

Jenkins ka SonarScanner analysis report SonarQube ko bhejta hai.

```text
JENKINS EC2
     |
     | HTTP - Port 9000
     | URL + Token
     v
SONARQUBE EC2
```

**SonarQube se Jenkins:**

SonarQube webhook ke through Quality Gate result Jenkins ko notify karta hai.

```text
SONARQUBE EC2
     |
     | Webhook
     | HTTP - Port 8080
     v
JENKINS EC2
```

## Webhook kya hai?

Webhook ek HTTP notification hai.

SonarQube analysis complete hone ke baad Jenkins ko Quality Gate result notify karta hai.

Webhook report upload nahi karta.

## Webhook URL

```text
http://JENKINS-IP:8080/sonarqube-webhook/
```

`JENKINS-IP` ki jagah actual Jenkins server ka IP ya reachable hostname use karna hai.

## Webhook banane ke steps

1. SonarQube dashboard open karo.
2. Administration par jao.
3. Configuration open karo.
4. Webhooks select karo.
5. Create Webhook par click karo.
6. Name enter karo, jaise `Jenkins-Webhook`.
7. URL enter karo:

```text
http://JENKINS-IP:8080/sonarqube-webhook/
```

8. Save karo.

`/sonarqube-webhook/` Jenkins SonarQube integration ka standard endpoint hai. Jenkins IP, port aur endpoint ko apne environment ke hisaab se use karna hai.

# 13. Jenkins mein SonarQube Configuration

Required Jenkins plugin:

- SonarQube Scanner for Jenkins

Configuration steps:

1. Manage Jenkins open karo.
2. System select karo.
3. SonarQube Servers section find karo.
4. Add SonarQube Server select karo.
5. Name enter karo: `SonarServer`.
6. SonarQube URL enter karo.
7. Authentication Token credential select karo.
8. Save karo.

Token ko Jenkins Credentials mein Secret Text ke roop mein store karo.

Token ko Jenkinsfile ya GitHub repository mein hardcode mat karo.

# 14. Jenkinsfile Example

```groovy
pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/USERNAME/REPOSITORY.git'
            }
        }

        stage('Maven Build') {
            steps {
                sh 'mvn clean package'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarServer') {
                    sh 'mvn sonar:sonar -Dsonar.projectKey=employee-app'
                }
            }
        }

        stage('Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Deploy to Tomcat') {
            steps {
                echo 'Quality Gate PASS - Start deployment'
                // Actual SSH/SCP deployment commands go here.
            }
        }
    }
}
```

Important:
- `main` ko apni actual Git branch se replace karo.
- GitHub URL ko apne repository URL se replace karo.
- `SonarServer` Jenkins mein configured server name hona chahiye.
- Tomcat deployment ke liye actual SSH/SCP command ya deployment integration configure karni hogi. `echo` sirf message print karta hai, WAR deploy nahi karta.

# 15. Quality Gate PASS vs FAIL

```mermaid
flowchart TB
    A["SonarQube Analysis Complete"]
    B["Quality Gate Result"]
    C{"PASS or FAIL?"}
    D["PASS"]
    E["FAIL"]
    F["Jenkins Deployment Stage"]
    G["SSH Connection"]
    H["WAR Transfer"]
    I["Tomcat Deploy"]
    J["Application Running"]
    K["Pipeline Abort"]
    L["Developer Fix Code"]

    A --> B --> C
    C -->|"PASS"| D --> F --> G --> H --> I --> J
    C -->|"FAIL"| E --> K --> L
```

| PASS | FAIL |
|---|---|
| Quality Gate conditions pass | Quality Gate conditions fail |
| Jenkins pipeline continues | Jenkins pipeline aborts |
| Deployment stage runs | Deployment stage skipped |
| WAR Tomcat par transfer hoti hai | New WAR deploy nahi hoti |

# 16. Tomcat Server ka kaam

Tomcat Java web application server hai.

Jenkins WAR file ko SSH/SCP ke through Tomcat server par transfer karta hai.

Example deployment flow:

```text
JENKINS SERVER
      |
      | SSH / SCP
      v
TOMCAT SERVER
      |
      v
WAR FILE RECEIVED
      |
      v
TOMCAT DEPLOYMENT
      |
      v
APPLICATION RUNNING
```

Example SCP command:

```bash
scp target/employee-app.war ec2-user@TOMCAT-IP:/path/to/tomcat/webapps/
```

Actual Tomcat installation path aur SSH user ke hisaab se destination change karna hoga.

# 17. Security Group Configuration

| Source | Destination | Port | Purpose |
|---|---|---:|---|
| User IP | Jenkins EC2 | 8080 | Jenkins dashboard |
| User IP | SonarQube EC2 | 9000 | SonarQube dashboard |
| User IP | Tomcat EC2 | 8080 | Application access |
| Jenkins EC2 | SonarQube EC2 | 9000 | Scanner report |
| SonarQube EC2 | Jenkins EC2 | 8080 | Webhook notification |
| Jenkins EC2 | Tomcat EC2 | 22 | SSH deployment |

Security:
- Same VPC mein private IPs aur Security Group references use karo.
- SSH port 22 ko `0.0.0.0/0` ke liye open mat rakho.
- Dashboard ports ko sirf trusted IPs tak restrict karo.

# 18. Complete CI/CD Sequence – Final Revision

```text
1. Developer writes Java code
          |
          v
2. GitHub - Code Push
          |
          v
3. Jenkins - Checkout
          |
          v
4. Maven - Clean + Compile + Test + Package
          |
          v
5. WAR - target/ folder
          |
          v
6. SonarScanner - Analysis Report
          |
          v
7. SonarQube - Quality Profile + Analysis
          |
          v
8. Compute Engine - Processing
          |
          v
9. Database - Analysis Data
          |
          v
10. Quality Gate - PASS / FAIL
          |
          v
11. Webhook - Result to Jenkins
          |
          v
12. Jenkins - Decision
          |
          +----------------------+
          |                      |
          v                      v
       PASS                    FAIL
          |                      |
          v                      v
     SSH to Tomcat          Pipeline Stop
          |                      |
          v                      v
      WAR Transfer          Developer Fix
          |
          v
     Tomcat Deploy
          |
          v
    Application Live
```

# 19. Important Interview Questions

**Q1. SonarQube kya hai?**

SonarQube ek code quality aur security analysis tool hai.

**Q2. SonarScanner kya karta hai?**

Project scan karke analysis report SonarQube server ko bhejta hai.

**Q3. Quality Profile kya hai?**

Ye define karta hai ki code ko kaunse rules ke according analyze karna hai.

**Q4. Quality Gate kya hai?**

Ye define karta hai ki analysis PASS hoga ya FAIL.

**Q5. Webhook kya karta hai?**

SonarQube Jenkins ko analysis aur Quality Gate result ki notification bhejta hai.

**Q6. Webhook report upload karta hai?**

Nahi. Scanner report upload karta hai. Webhook result notify karta hai.

**Q7. SonarQube code ko fix karta hai?**

Nahi. Ye issues identify karke report deta hai.

**Q8. WAR kab generate hoti hai?**

Maven ke package phase mein.

**Q9. Quality Gate FAIL hone par WAR delete hoti hai?**

Zaroori nahi. WAR `target/` mein reh sakti hai, lekin Jenkins deployment stage abort kar sakta hai.

**Q10. Jenkins Tomcat se kaise connect hota hai?**

SSH/SCP ya configured deployment integration ke through.

# 20. Sabse Important 4 Connections

| Connection | Direction | Purpose |
|---|---|---|
| GitHub → Jenkins | Incoming | Source code checkout |
| Jenkins → SonarQube | Outgoing | Analysis report submit |
| SonarQube → Jenkins | Incoming | Webhook PASS/FAIL notification |
| Jenkins → Tomcat | Outgoing | WAR deployment |

**Final Concept:**

- GitHub code provide karta hai.
- Jenkins pipeline execute karta hai.
- Maven Java project build karke WAR banata hai.
- SonarScanner analysis report SonarQube ko bhejta hai.
- SonarQube code quality check karke Quality Gate result deta hai.
- Webhook Jenkins ko result notify karta hai.
- PASS hone par Jenkins SSH ke through WAR Tomcat par deploy karta hai.
- FAIL hone par deployment stage stop ho jata hai.
