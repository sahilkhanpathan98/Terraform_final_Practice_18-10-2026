# Jenkins Inbound Agent — Complete Practical Guide

> Simple Hinglish notes: Controller–Agent architecture, `agent.jar`, commands, networking, authentication, Node configuration, testing, troubleshooting, and security.

---

## 1. Inbound Agent kya hota hai?

Jenkins mein **Controller** jobs/pipelines ko manage aur schedule karta hai. **Agent** machine par actual build/test/deployment commands execute hoti hain.

Inbound launch method mein:

- Agent EC2 **khud Controller ke Jenkins endpoint par connection initiate** karta hai.
- Controller Agent ko authenticate karta hai.
- Connection establish hone ke baad Controller Agent ko tasks assign kar sakta hai.
- Agent task execute karke console output aur result Controller ko communicate karta hai.
- Build complete hone par Agent aam taur par connected rehta hai; har build ke baad disconnect hona zaroori nahi.

### SSH vs Inbound direction

```text
SSH launch:
Controller  ──SSH request──>  Agent

Inbound launch:
Agent  ──initiates Jenkins connection──>  Controller
```

Dono methods mein pipeline Controller manage karta hai, lekin build Agent par run ho sakta hai.

---

## 2. Architecture / complete flow

```text
                JENKINS CONTROLLER EC2
          ┌────────────────────────────────┐
          │ Jenkins server                │
          │ Node configuration             │
          │ Inbound agent endpoint         │
          └───────────────┬────────────────┘
                          ▲
           Agent initiates│persistent remoting connection
                          │ (WebSocket over HTTP(S))
                          │
          ┌───────────────┴────────────────┐
          │          AGENT EC2             │
          │ Java installed                 │
          │ agent.jar downloaded           │
          │ agent process running          │
          │ Build workspace                │
          └────────────────────────────────┘

Pipeline/job:
Controller schedules task ──connection──> Agent executes
Agent sends console output/result ───────> Controller
```

### End-to-end steps

1. Controller par Permanent Agent/Node create karte hain.
2. Launch method: **Launch agent by connecting it to the controller** select karte hain.
3. Agent EC2 se Controller ke Jenkins endpoint tak network reachability verify karte hain.
4. Agent EC2 par Java install/verify karte hain.
5. Agent EC2 par Controller se `agent.jar` download karte hain.
6. Jenkins Node page se generated inbound command/secret use karke Agent process start karte hain.
7. Agent Controller se connect hota hai; authentication successful hone par Node online dikhta hai.
8. Pipeline mein Agent ka label select hota hai.
9. Controller task assign karta hai; Agent commands execute karta hai.
10. Agent console output aur completion status Controller ko communicate karta hai.

---

## 3. `agent.jar` kya hai?

`agent.jar` Jenkins Agent ka Java program hai. Java is JAR ko execute karta hai. Ye Agent process ko Jenkins Controller ke saath remoting communication establish karne mein madad karta hai.

### Kaun deta hai?

Jenkins Controller apne endpoint se JAR download provide karta hai. Agent EC2 download request bhejta hai; file **Agent EC2 par save** hoti hai.

### `jnlpJars` ka matlab

URL path:

```text
http://CONTROLLER_PRIVATE_IP:8080/jnlpJars/agent.jar
```

- `http://` — protocol
- `CONTROLLER_PRIVATE_IP` — Controller ka private IP/DNS, jab Agent aur Controller same VPC/network mein hon
- `8080` — Jenkins HTTP port, agar installation isi port par configured hai
- `/jnlpJars/` — Jenkins ka agent JAR download endpoint (historical JNLP terminology)
- `agent.jar` — downloadable agent program

`agent.jar` file khud secret nahi hoti. Agent authentication secret alag hota hai.

---

## 4. Prerequisites

### Controller EC2

- Jenkins installed and running.
- Jenkins URL/port Agent se reachable.
- Inbound WebSocket use karne par Jenkins HTTP(S) endpoint accessible.
- Jenkins Node configured with correct agent name and label.

### Agent EC2

- Supported Java runtime installed.
- `wget` ya `curl` available.
- Controller URL reachable.
- Agent working directory writable by the account that runs agent.
- Inbound agent launch command/secret Jenkins UI se available.

### AWS Security Groups

WebSocket inbound connection ke liye:

- Controller Security Group par Jenkins port (commonly 8080, or 443 if HTTPS/reverse proxy) allow karein.
- Source ideally **Agent EC2 ke Security Group** ya trusted private CIDR tak restrict karein.
- Agent ko outbound connection Controller ke Jenkins endpoint tak allow hona chahiye.
- SSH port 22 inbound method ki requirement nahi hai.
- Classic inbound TCP agent port (often 50000) WebSocket mode mein generally required nahi hota. Agar classic TCP mode configure kiya hai, tab Jenkins ke configured agent TCP port ko restricted source se allow karein.
- Jenkins 8080 ko internet-wide `0.0.0.0/0` ke liye expose na karein; lab mein bhi source ko apne IP/Agent SG tak limit karein.

---

## 5. Agent EC2 par Java verify/install

OS pehle identify karein:

```bash
cat /etc/os-release
java -version
```

Amazon Linux 2023 par Java 21 Corretto ka example:

```bash
sudo dnf install -y java-21-amazon-corretto wget
java -version
```

Amazon Linux 2 par package availability/version alag ho sakti hai; OS ke hisaab se supported Java package use karein. Jenkins Controller aur Agent ke liye Jenkins version ki Java compatibility requirements check karein.

---

## 6. Controller URL / IP kaise choose karein?

Agar dono EC2 same VPC mein hain, **Controller ki Private IP** ya private DNS use karein. Public IP ki zaroorat nahi, jab private networking available ho.

Example placeholder:

```text
Controller private IP: 172.31.44.156
Agent private IP:     172.31.32.140
Jenkins port:         8080
```

Agent EC2 se connectivity check:

```bash
curl -I http://172.31.44.156:8080/login
```

Successful HTTP response (jaise 200, 403, 302) network/HTTP endpoint reachable hone ka indication hai. Timeout/refused ho to URL, Jenkins service, route, NACL aur Security Groups check karein.

---

## 7. `agent.jar` download command

**Ye command Agent EC2 par run hoti hai:**

```bash
wget http://172.31.44.156:8080/jnlpJars/agent.jar
```

Alternative:

```bash
curl -fLO http://172.31.44.156:8080/jnlpJars/agent.jar
```

Verify:

```bash
ls -lh agent.jar
file agent.jar
```

### Command ka breakdown

```bash
wget http://172.31.44.156:8080/jnlpJars/agent.jar
```

- `wget` — URL se file download utility
- Controller IP/hostname — file serve karne wala Jenkins
- `:8080` — configured Jenkins port
- `/jnlpJars/agent.jar` — download path
- Downloaded file — current directory mein `agent.jar`

**Important:** `wget` sirf JAR download karta hai; Agent ko online nahi karta.

---

## 8. Agent work directory create karein

Agent EC2 par us Linux account ke taur par run karein jo Jenkins agent process chalaye ga (example `ec2-user`):

```bash
mkdir -p /home/ec2-user/jenkins-agent
cd /home/ec2-user/jenkins-agent
```

Agar `agent.jar` kisi doosri directory mein download ki hai, usko work directory mein copy karein, ya command mein uska actual path specify karein.

Directory agent user ke liye writable honi chahiye.

---

## 9. Jenkins UI par inbound Node configure karein

Jenkins UI:

1. **Manage Jenkins → Nodes** (UI version ke mutabiq “Manage Nodes and Clouds” bhi ho sakta hai).
2. **New Node**.
3. Node name example: `linux-agent-inbound`.
4. **Permanent Agent** select karein.
5. Configure:

| Setting | Example |
|---|---|
| Name | `linux-agent-inbound` |
| Remote root directory | `/home/ec2-user/jenkins-agent` |
| Labels | `inbound-linux` |
| Executors | `1` (lab example) |
| Usage | As needed |
| Launch method | **Launch agent by connecting it to the controller** |

6. Save.
7. Node detail page par inbound agent ke connection instructions/command dekhein. Jenkins version/plugin ke hisaab se exact command presentation differ kar sakti hai.

Node name command ke `-name` value se exactly match kare.

---

## 10. Agent ko Controller se connect karna

Jenkins Node page par dikhayi gayi current generated command ko follow karein. Conceptual WebSocket command ka example:

```bash
java -jar agent.jar \
  -url http://172.31.44.156:8080/ \
  -secret YOUR_AGENT_SECRET \
  -name linux-agent-inbound \
  -webSocket \
  -workDir "/home/ec2-user/jenkins-agent"
```

### Parameters

| Parameter | Meaning |
|---|---|
| `java -jar agent.jar` | Java agent program start karta hai |
| `-url` | Jenkins Controller ka URL |
| `-secret` | Node ke liye Jenkins-generated authentication secret |
| `-name` | Jenkins Node name, UI se match hona chahiye |
| `-webSocket` | Jenkins endpoint par WebSocket remoting use karta hai |
| `-workDir` | Agent ke files/logs/work ke liye directory |

**Security:** `YOUR_AGENT_SECRET` ko real generated secret se replace karein. Secret screenshots, GitHub, public logs ya chat mein share na karein. Secret ko command history/process listings mein expose hone ka risk ho sakta hai; production mein secure service/secret handling use karein.

Agar Jenkins UI generated command mein different flags/URL dikhaye, **UI ki command ko priority dein**.

---

## 11. Controller ko kaise pata chalta hai Agent connected/ready hai?

Agent ek baar “done” message bhej kar disconnect nahi hota. Agent process Controller ke saath remoting connection maintain karta hai.

- Agent Controller endpoint par connect karta hai.
- Jenkins authentication validate karta hai.
- Remoting channel establish hota hai.
- Controller Node ko online/connected mark karta hai.
- Controller connection par tasks assign karta hai.
- Agent task execute karta hai.
- Agent console output, exit status aur result Controller ko communicate karta hai.
- Build finish hone par Agent generally connected aur next task ke liye available rehta hai.

**Agent ka build complete karna ≠ Agent ka Controller se disconnect hona.**

---

## 12. Pipeline se test

Node label `inbound-linux` diya ho to:

```groovy
pipeline {
    agent {
        label 'inbound-linux'
    }

    stages {
        stage('Verify Inbound Agent') {
            steps {
                sh '''
                    echo "Host:"
                    hostname
                    echo "User:"
                    whoami
                    echo "Java:"
                    java -version
                    echo "Build running on inbound agent"
                '''
            }
        }
    }
}
```

Expected: `hostname` Agent EC2 ka host dikhaye, aur console output Controller Jenkins UI mein appear ho.

---

## 13. Node Online nahi ho to troubleshooting

| Symptom | Possible check |
|---|---|
| Connection timed out | Controller IP/port, SG, route, NACL |
| Connection refused | Jenkins service/port listen kar raha hai? |
| Invalid secret / authentication failure | Node name aur generated secret/current command verify |
| `java: command not found` | Agent par Java install/PATH |
| Work directory permission denied | `-workDir` owner/permissions |
| JAR download 404 | Jenkins URL/context path/endpoint/version |
| Agent connects then drops | Agent process logs, Java compatibility, network stability |
| Node remains offline | Exact node name, launch mode, command flags and Jenkins logs |

Useful checks:

```bash
java -version
ls -lh agent.jar
curl -I http://CONTROLLER_PRIVATE_IP:8080/login
```

---

## 14. Auto-start after EC2 reboot

Manual terminal command session close hone par Agent process stop ho sakta hai. Persistent production/lab setup ke liye:

- Agent process ko `systemd` service ke through run karein.
- Service correct Linux user ke under run ho.
- Secret securely store karein, service file mein plain-text secret expose na karein where avoidable.
- Restart policy and logs configure karein.
- EC2 reboot ke baad service auto-start verify karein.

Inbound mode apne aap EC2 create/terminate nahi karta. Automatic EC2 agent provisioning/scaling ke liye Jenkins cloud/EC2 plugin aur cloud configuration chahiye.

---

## 15. Security checklist

- Jenkins Controller ko public internet se unnecessarily expose na karein.
- Security Group source restrict karein.
- Agent secret/private credentials share na karein.
- HTTPS use karein where appropriate.
- Agent OS user ko least privilege dein.
- Jenkins UI generated inbound command/secret ko private rakhein.
- Jenkins version aur Java compatibility/support check karein.

---

## Quick recap

```text
Node create (Inbound launch method)
        ↓
Agent EC2 → Controller endpoint se agent.jar download
        ↓
Java agent.jar + URL + generated secret + node name
        ↓
Agent Controller ko connection initiate karta hai
        ↓
Authentication + remoting channel established
        ↓
Node Online
        ↓
Controller job assign karta hai
        ↓
Agent build execute karta hai
        ↓
Agent output/result Controller ko report karta hai
        ↓
Agent available rehta hai for next job
```
