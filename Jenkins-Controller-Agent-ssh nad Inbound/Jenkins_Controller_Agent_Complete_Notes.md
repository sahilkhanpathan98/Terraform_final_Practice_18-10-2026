# Jenkins Controller--Agent Setup on AWS EC2

## Complete Sequential Practical Notes (Amazon Linux 2023)

> **Goal:** Do Jenkins kaam kaise karta hai, Controller aur Agent EC2 ka
> setup kaise hota hai, SSH authentication ke liye kaunsi files use hoti
> hain, IP addresses kahan use hote hain, permissions kya hoti hain, aur
> build output Controller tak kaise aata hai --- sab ek sequence mein.

------------------------------------------------------------------------

# 1. Overall Architecture

Humare paas do EC2 instances hain:

  -----------------------------------------------------------------------
  Detail                  Jenkins Controller EC2  Jenkins Agent EC2
  ----------------------- ----------------------- -----------------------
  Role                    Manager                 Worker

  Private IP              `172.31.35.102`         `172.31.37.113`

  Instance type           `t3.small`              `t3.micro`

  Login user              `ec2-user` (OS login)   `ec2-user` (OS login)

  Jenkins                 Installed               Install nahi karna

  Java                    Jenkins run karne ke    Agent process run karne
                          liye installed          ke liye installed

  Build tools             Optional; ideally build Terraform/Docker jaise
                          Agent par               tools, requirement ke
                                                  hisaab se
  -----------------------------------------------------------------------

**Important:** Dono EC2 par Jenkins install karna zaroori nahi. Is setup
mein Jenkins Controller par install hota hai. Agent par Java aur build
ke liye required tools install hote hain.

## Architecture flow diagram

``` mermaid
flowchart TD
    G[GitHub / Git Repository] -->|Webhook ya polling trigger| C[Jenkins Controller EC2]
    U[User clicks Build Now] --> C
    C --> P[Pipeline / Jenkinsfile]
    P --> S[Controller schedules build]
    S -->|SSH se agent launch / Remoting connection| A[Jenkins Agent EC2]
    A --> T[Terraform / Docker / Build Commands]
    T --> R[Build logs + exit status]
    R -->|Jenkins Remoting channel| C
    C --> UI[Console Output + Build Status in Jenkins UI]
```

------------------------------------------------------------------------

# 2. Controller aur Agent ka kaam

## Jenkins Controller

Controller Jenkins ka manager hai. Iske main kaam:

1.  Jenkins UI provide karna.
2.  Jobs aur Pipelines manage karna.
3.  Triggers receive karna --- jaise GitHub webhook, SCM polling,
    scheduled trigger.
4.  Pipeline padhna aur build schedule karna.
5.  Suitable Agent select karna --- label ke basis par.
6.  Agent ke saath communication maintain karna.
7.  Agent se aane wale console logs aur build status ko Jenkins UI mein
    dikhana.

## Jenkins Agent

Agent worker machine hai. Iske kaam:

1.  Controller se assigned build task receive karna.
2.  Pipeline ke steps execute karna.
3.  Terraform, Docker, Java, Git jaise required tools run karna.
4.  Console output aur execution status Controller ko wapas bhejna.

**Yaad rakho:** Pipeline/Jenkinsfile Controller ke Jenkins job mein
configure hoti hai. Agent par alag se Jenkins job create nahi karte.
Agent assigned commands execute karta hai.

------------------------------------------------------------------------

# 3. Dono EC2 par kya install hota hai?

## Controller EC2 par

-   Java --- Jenkins ko run karne ke liye.
-   Jenkins --- Controller service.
-   SSH client --- Agent se SSH connection establish karne ke liye.
-   Required build tools --- sirf tab, jab Controller par bhi build
    chalana ho.

Amazon Linux 2023 par example commands:

``` bash
sudo dnf update -y
sudo dnf install java-21-amazon-corretto -y
java -version
```

Jenkins repository configure karke Jenkins install karne ke baad:

``` bash
sudo systemctl enable jenkins
sudo systemctl start jenkins
sudo systemctl status jenkins
```

> Jenkins installation ke liye apne installed Jenkins release ki
> official installation instructions follow karo. Java version Jenkins
> release ke supported requirements ke saath match hona chahiye.

SSH client check:

``` bash
ssh -V
```

## Agent EC2 par

-   Java --- Jenkins Agent/Remoting process chalane ke liye.
-   SSH server (`sshd`) --- Controller ko SSH login allow karne ke liye.
-   Build tools --- jaise Terraform, Docker, Git; Pipeline mein jo tools
    use honge.

Example:

``` bash
sudo dnf update -y
sudo dnf install java-21-amazon-corretto openssh-server git -y
java -version
sudo systemctl enable sshd
sudo systemctl start sshd
sudo systemctl status sshd
```

Agar Agent par Terraform/Docker build chalana hai, toh woh tools bhi
Agent par install hone chahiye.

------------------------------------------------------------------------

# 4. Network: Public IP aur Private IP kahan use hote hain?

Is lab mein dono EC2 same VPC/network environment mein hain.

  -----------------------------------------------------------------------
  Connection / Purpose    Kaunsa IP use hoga?     Reason
  ----------------------- ----------------------- -----------------------
  Apne laptop se          Controller ka Public    Internet se browser
  Controller Jenkins UI   IP/DNS                  access

  Apne laptop se EC2 SSH  Relevant EC2 ka Public  Internet se SSH, agar
                          IP/DNS                  network rules allow
                                                  karein

  Controller se Agent SSH Agent ka Private IP     Same VPC ke andar
                          `172.31.37.113`         private communication

  Jenkins Node Host field Agent ka Private IP     Controller ko Agent tak
                          `172.31.37.113`         pahunchna hai

  Agent se Controller ko  Established Remoting    Existing communication
  response                connection              channel par response
  -----------------------------------------------------------------------

### Simple example

``` text
Your Laptop
    |
    | Browser: http://CONTROLLER-PUBLIC-IP:8080
    v
Controller EC2
Private IP: 172.31.35.102
Public IP: AWS-assigned public IP
    |
    | SSH to Agent private IP, port 22
    v
Agent EC2
Private IP: 172.31.37.113
Public IP: AWS-assigned public IP (if assigned)
```

**Important points:**

-   Controller ke Node configuration mein Agent ka **Private IP** diya
    jata hai.
-   Controller ki private key Controller par hi rehti hai.
-   Public IP ko Jenkins Node Host field mein use karna zaroori nahi,
    jab dono instances same VPC mein private routing se communicate kar
    sakte hain.
-   Security Group mein Controller se Agent ke port `22` par SSH allow
    hona chahiye.
-   Jenkins UI ke liye Controller par port `8080` ko sirf trusted IPs se
    allow karna safer hai.
-   SSH port `22` ko internet ke liye `0.0.0.0/0` par open mat rakho.

------------------------------------------------------------------------

# 5. SSH Authentication ka basic concept

Controller ko Agent par SSH login karna hai. Iske liye SSH key pair use
hota hai:

-   **Private key:** Controller ke paas secret rehti hai.
-   **Public key:** Agent ke `authorized_keys` file mein add hoti hai.

``` mermaid
flowchart LR
    C[Controller] -->|Private key se prove karta hai identity| S[SSH authentication]
    S -->|Agent public key entry verify karta hai| A[Agent authorized_keys]
    A -->|Authentication successful| OK[SSH login allowed]
```

**Important:** Private key ko Agent par copy nahi karna. Agent par
Controller ki matching public key add hoti hai.

------------------------------------------------------------------------

# 6. Controller EC2 par kaunsi directories aur files banti hain?

Jenkins service aam taur par Linux par `jenkins` OS user ke under run
hoti hai.

Jenkins user ka home directory:

``` text
/var/lib/jenkins/
```

SSH files ke liye directory:

``` text
/var/lib/jenkins/.ssh/
```

Is directory mein key pair aur `known_hosts` file rakhe jaate hain:

``` text
/var/lib/jenkins/
└── .ssh/
    ├── jenkins_agent_key
    ├── jenkins_agent_key.pub
    └── known_hosts
```

### Har file ka purpose

  -------------------------------------------------------------------------
  File                      Kahan hai?              Kaam
  ------------------------- ----------------------- -----------------------
  `jenkins_agent_key`       Controller `.ssh`       Private key; Jenkins
                                                    isse Agent par
                                                    authenticate karta hai

  `jenkins_agent_key.pub`   Controller `.ssh`       Public key; iski copy
                                                    Agent ke
                                                    `authorized_keys` mein
                                                    hoti hai

  `known_hosts`             Controller `.ssh`       Agent SSH server ki
                                                    host key/fingerprint
                                                    record karta hai
  -------------------------------------------------------------------------

### Controller par key pair generate karna

``` bash
sudo -u jenkins ssh-keygen -t ed25519 -C "jenkins-agent"
```

Prompt par file path maange toh:

``` text
/var/lib/jenkins/.ssh/jenkins_agent_key
```

Private key ko secret rakho. Uska content chat, Git repository,
screenshot ya public location mein share mat karo.

### Controller par ownership aur permissions

``` bash
sudo chown jenkins:jenkins /var/lib/jenkins/.ssh
sudo chmod 700 /var/lib/jenkins/.ssh

sudo chown jenkins:jenkins /var/lib/jenkins/.ssh/jenkins_agent_key
sudo chmod 600 /var/lib/jenkins/.ssh/jenkins_agent_key

sudo chown jenkins:jenkins /var/lib/jenkins/.ssh/jenkins_agent_key.pub
sudo chmod 644 /var/lib/jenkins/.ssh/jenkins_agent_key.pub

sudo touch /var/lib/jenkins/.ssh/known_hosts
sudo chown jenkins:jenkins /var/lib/jenkins/.ssh/known_hosts
sudo chmod 600 /var/lib/jenkins/.ssh/known_hosts
```

### Permissions ka matlab

  Permission          Meaning
  ------------------- ---------------------------------------------------
  `700` directory     Owner hi directory read/write/enter kar sakta hai
  `600` private key   Sirf owner read/write kar sakta hai
  `644` public key    Owner read/write; others read
  `600` known_hosts   Owner read/write

**Kyun?** SSH private key ko doosre users read kar sakein toh security
risk hota hai. Isliye private key par `600` aur `.ssh` directory par
`700` rakhte hain.

### Agent ki host key ko Controller ke known_hosts mein add karna

``` bash
sudo -u jenkins ssh-keyscan -H 172.31.37.113
```

Output ko `known_hosts` mein append karne ka example:

``` bash
sudo ssh-keyscan -H 172.31.37.113 | sudo tee -a /var/lib/jenkins/.ssh/known_hosts
sudo chown jenkins:jenkins /var/lib/jenkins/.ssh/known_hosts
sudo chmod 600 /var/lib/jenkins/.ssh/known_hosts
```

`known_hosts` mein Agent ke SSH server ki host key hoti hai. Isse
Controller check karta hai ki woh expected SSH host se connect kar raha
hai.

> Security note: `ssh-keyscan` host key collect karta hai, lekin uski
> authenticity khud verify nahi karta. Production environment mein
> fingerprint ko trusted source se independently verify karke hi accept
> karo.

------------------------------------------------------------------------

# 7. Agent EC2 par kaunsi directories aur files banti hain?

Agent par Linux login user is lab mein `ec2-user` hai.

Agent ka home:

``` text
/home/ec2-user/
```

SSH directory:

``` text
/home/ec2-user/.ssh/
```

Iske andar important file:

``` text
/home/ec2-user/.ssh/
└── authorized_keys
```

### `authorized_keys` ka purpose

Is file mein un public keys ki entries hoti hain jinhe is Linux user ke
roop mein SSH login karne ki permission hai.

Humne Controller ki public key ko Agent ke:

``` text
/home/ec2-user/.ssh/authorized_keys
```

mein add kiya.

### Agent par directory aur file permissions

``` bash
mkdir -p /home/ec2-user/.ssh

chmod 700 /home/ec2-user/.ssh
chmod 600 /home/ec2-user/.ssh/authorized_keys

chown -R ec2-user:ec2-user /home/ec2-user/.ssh
```

  Path                       Permission Purpose
  ------------------------ ------------ ----------------------------------------
  `/home/ec2-user/.ssh/`          `700` SSH directory private rakhta hai
  `authorized_keys`               `600` Sirf ec2-user read/write kar sakta hai

### Controller ki public key Agent par add karna

Controller par public key display karo:

``` bash
sudo cat /var/lib/jenkins/.ssh/jenkins_agent_key.pub
```

Iska **poora public key line** copy karo. Agent par:

``` bash
mkdir -p /home/ec2-user/.ssh
nano /home/ec2-user/.ssh/authorized_keys
```

Public key ko ek hi line mein paste karke save karo. Phir:

``` bash
chmod 700 /home/ec2-user/.ssh
chmod 600 /home/ec2-user/.ssh/authorized_keys
chown -R ec2-user:ec2-user /home/ec2-user/.ssh
```

**Yaad rakho:** Controller ki `.pub` key ki line Agent ke
`authorized_keys` mein jaati hai. Private key kabhi nahi.

------------------------------------------------------------------------

# 8. `known_hosts` aur `authorized_keys` mein difference

Ye dono files SSH mein alag-alag security checks karti hain.

  -------------------------------------------------------------------------
  File                Machine           Kiski key store   Sawal ka jawab
                                        karti hai?        
  ------------------- ----------------- ----------------- -----------------
  `known_hosts`       Controller        Agent SSH server  "Kya main
                                        ki host key       expected Agent
                                                          server se connect
                                                          ho raha hoon?"

  `authorized_keys`   Agent             Allowed client ki "Kya is client ko
                                        public key, yahan ec2-user ke roop
                                        Controller ki     mein login ki
                                                          permission hai?"
  -------------------------------------------------------------------------

### Easy example

-   `known_hosts` = Controller Agent ke server ko pehchanta hai.
-   `authorized_keys` = Agent Controller ko login ki permission deta
    hai.

SSH authentication ke dauraan dono ka role hota hai, lekin dono ek
doosre ka replacement nahi hain.

------------------------------------------------------------------------

# 9. Jenkins UI mein Credentials kaise configure hote hain?

Controller ki private key Jenkins Credentials store mein add karte hain.

Jenkins UI mein:

1.  **Manage Jenkins**
2.  **Credentials**
3.  Appropriate store/domain select karo.
4.  **Add Credentials**
5.  Kind: `SSH Username with private key`

Fields:

  Field         Value
  ------------- -------------------------------
  Kind          SSH Username with private key
  Username      `ec2-user`
  Private Key   Enter directly
  ID            `agent-ssh-key`

Private Key field mein Controller ki **complete private key** paste hoti
hai, including BEGIN aur END lines. Private key ka content kisi ke saath
share nahi karna.

Jenkins Credentials ka ID `agent-ssh-key` hai. Node configuration mein
isi ID ko select karte hain.

**Note:** Jenkins Credentials mein private key save karna aur Controller
ke `.ssh` folder mein private key rakhna do alag storage locations hain.
Credentials ID se Jenkins ko batate hain ki Agent SSH login ke liye
kaunsa credential use karna hai.

------------------------------------------------------------------------

# 10. Jenkins Controller mein Agent/Node configure karna

Jenkins UI mein:

1.  **Manage Jenkins**
2.  **Nodes** (ya Nodes and Clouds)
3.  **New Node**
4.  Node name: `Agent-1`
5.  Type: Permanent Agent

Example configuration:

  Setting                          Value
  -------------------------------- -------------------------------------------
  Name                             `Agent-1`
  Number of executors              `1`
  Remote root directory            `/home/ec2-user/jenkins-agent`
  Labels                           `terraform` (ya jo label tum choose karo)
  Usage                            As per requirement
  Launch method                    Launch agents via SSH
  Host                             `172.31.37.113`
  Port                             `22`
  Credentials                      `agent-ssh-key`
  Host Key Verification Strategy   Known hosts file

### Remote root directory kya hai?

``` text
/home/ec2-user/jenkins-agent
```

Ye Agent EC2 par Jenkins Agent ke kaam ki directory hai. Jenkins ismein
Remoting files, jaise `remoting.jar`, aur agent-related data/workspace
content manage karta hai.

Agar directory pehle se nahi hai, toh SSH launch process ke dauraan
Jenkins ise create kar sakta hai, provided login user ke paas permission
ho.

Ye `.ssh` directory nahi hai. Dono ka purpose alag hai:

-   `/home/ec2-user/.ssh/` = SSH authentication files.
-   `/home/ec2-user/jenkins-agent/` = Jenkins Agent runtime/working
    directory.

------------------------------------------------------------------------

# 11. SSH connection se Agent Online hone tak ka sequence

``` mermaid
sequenceDiagram
    participant C as Controller EC2
    participant K as Controller known_hosts
    participant A as Agent EC2
    participant AK as Agent authorized_keys
    participant J as Jenkins UI

    C->>A: SSH connection to 172.31.37.113:22
    C->>K: Agent host key check
    K-->>C: Host key matches
    C->>A: SSH login as ec2-user
    A->>AK: Check Controller public key authorization
    AK-->>A: Public key is allowed
    A-->>C: SSH authentication successful
    C->>A: Transfer remoting.jar / start agent process
    A->>A: Run Java remoting process
    A-->>C: Remoting channel established
    C-->>J: Agent status = Online
```

Sequence ko simple words mein:

1.  Controller Agent ke private IP `172.31.37.113` par SSH connection
    open karta hai.
2.  Controller `known_hosts` mein Agent ki host key check karta hai.
3.  Controller Jenkins credential mein stored private key se prove karta
    hai ki uske paas matching private key hai.
4.  Agent `authorized_keys` mein matching public key check karta hai.
5.  Authentication successful hone par SSH login establish hota hai.
6.  Jenkins Agent ke remote root directory mein `remoting.jar`
    transfer/start karta hai.
7.  Agent par Java Remoting process run hota hai.
8.  Agent Jenkins Controller mein **Online** show hota hai.

------------------------------------------------------------------------

# 12. Build ka complete flow: Trigger se output tak

Ab Agent Online hai. Iske baad Jenkins Pipeline build ko Agent par run
kar sakti hai.

``` mermaid
flowchart TD
    A[Developer pushes code to Git] --> B[Webhook / Polling / Schedule Trigger]
    B --> C[Jenkins Controller receives trigger]
    C --> D[Controller loads Pipeline]
    D --> E[Pipeline selects Agent using label]
    E --> F[Build steps sent through Jenkins Remoting]
    F --> G[Agent executes commands]
    G --> H[Terraform / Docker / Test output]
    H --> I[Agent sends logs and status back]
    I --> J[Controller receives execution updates]
    J --> K[Console Output in Jenkins UI]
    K --> L[Build SUCCESS / FAILURE]
```

### Example Jenkinsfile

Node configuration mein jo label diya hai, Pipeline mein wahi exact
label use karna.

``` groovy
pipeline {
    agent {
        label 'terraform'
    }

    stages {
        stage('Check Agent') {
            steps {
                sh 'hostname'
                sh 'whoami'
            }
        }

        stage('Terraform Version') {
            steps {
                sh 'terraform version'
            }
        }
    }
}
```

Agar Agent par ye run hota hai, toh `hostname` Agent ka hostname
dikhayega. Example:

``` text
ip-172-31-37-113
ec2-user
Terraform v1.10.5
Finished: SUCCESS
```

### Output Controller tak kaise aata hai?

Agent output ko manually email ya kisi alag file ke through Controller
ko nahi bhejta. Jenkins Remoting communication channel ke through
command output, console logs aur execution status Controller tak aate
hain. Controller unhe Jenkins UI ke **Console Output** mein display
karta hai.

**Important:** Har stage ka output Jenkins UI mein dikh sakta hai. Lekin
agar build artifact (jaise `.zip`, `.jar`, report file) ko save/share
karna hai, toh uske liye `archiveArtifacts`, artifact repository, ya
kisi storage ka alag configuration chahiye.

------------------------------------------------------------------------

# 13. Trigger aur Agent ka relation

Trigger batata hai **build kab start hoga**. Pipeline ka `agent`/`label`
batata hai **build kahan execute hoga**.

  Trigger              Meaning
  -------------------- --------------------------------------------------
  Build Now            User manually build start karta hai
  GitHub Webhook       Repository event par build start ho sakta hai
  Poll SCM             Jenkins interval par SCM changes check karta hai
  Build periodically   Fixed schedule par build start hota hai

Example:

``` groovy
pipeline {
    agent {
        label 'terraform'
    }

    triggers {
        cron('H/5 * * * *')
    }

    stages {
        stage('Build') {
            steps {
                sh 'terraform version'
            }
        }
    }
}
```

Is example mein trigger schedule ke hisaab se build start karta hai aur
label `terraform` wala Agent build execute karta hai.

------------------------------------------------------------------------

# 14. Important directories --- quick revision

## Controller EC2

``` text
/var/lib/jenkins/
└── .ssh/
    ├── jenkins_agent_key       # Private key
    ├── jenkins_agent_key.pub   # Public key
    └── known_hosts             # Agent SSH host key
```

## Agent EC2

``` text
/home/ec2-user/
├── .ssh/
│   └── authorized_keys         # Controller ki allowed public key
│
└── jenkins-agent/              # Jenkins Agent remote root directory
    └── remoting.jar            # Jenkins remoting runtime (Jenkins manages it)
```

------------------------------------------------------------------------

# 15. Commands se setup verify karna

## Controller par

Jenkins service:

``` bash
sudo systemctl status jenkins
```

Jenkins user ki SSH files:

``` bash
sudo ls -la /var/lib/jenkins/.ssh/
```

Ownership aur permissions:

``` bash
sudo stat -c '%A %a %U:%G %n' /var/lib/jenkins/.ssh
sudo stat -c '%A %a %U:%G %n' /var/lib/jenkins/.ssh/jenkins_agent_key
sudo stat -c '%A %a %U:%G %n' /var/lib/jenkins/.ssh/known_hosts
```

Agent host entry check:

``` bash
sudo -u jenkins ssh-keygen -F 172.31.37.113
```

## Agent par

SSH service:

``` bash
sudo systemctl status sshd
```

SSH files:

``` bash
ls -la /home/ec2-user/.ssh/
```

Permissions:

``` bash
stat -c '%A %a %U:%G %n' /home/ec2-user/.ssh
stat -c '%A %a %U:%G %n' /home/ec2-user/.ssh/authorized_keys
```

Remote root directory:

``` bash
ls -la /home/ec2-user/jenkins-agent/
```

------------------------------------------------------------------------

# 16. Troubleshooting --- common errors

  -----------------------------------------------------------------------
  Error / Problem                     Kya check karna hai?
  ----------------------------------- -----------------------------------
  Connection timed out                Agent Security Group, private IP,
                                      VPC routing, port 22

  Permission denied (publickey)       Correct username, public key in
                                      `authorized_keys`, correct Jenkins
                                      private key

  Host key verification failed        Controller ka `known_hosts` entry
                                      aur Agent ki actual host key

  `PEM problem: unknown type`         Jenkins credential mein complete
                                      private key paste hui hai ya nahi;
                                      BEGIN/END lines bhi honi chahiye

  Java not found                      Agent par Java install aur PATH
                                      check

  Remote root directory error         Path, ownership, write permission
                                      check

  Agent offline                       Node log, SSH connectivity, Java
                                      process aur network check
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 17. Security checklist

-   [ ] Private key sirf Controller/Jenkins Credentials mein protected
    rahe.
-   [ ] Private key ko GitHub, chat, screenshots ya public documents
    mein share na karein.
-   [ ] Agent ke `authorized_keys` mein sirf trusted public keys
    rakhein.
-   [ ] Controller ke `known_hosts` mein verified Agent host key
    rakhein.
-   [ ] `.ssh` directory permission `700` rakhein.
-   [ ] Private key aur `authorized_keys` permission `600` rakhein.
-   [ ] SSH port `22` ko sirf Controller ke Security Group/source se
    allow karein.
-   [ ] Jenkins UI port `8080` ko trusted IPs se restrict karein.
-   [ ] Agar private key kabhi expose ho jaaye, toh us key ko rotate
    karein: naya key pair banayein, nayi public key Agent par add
    karein, Jenkins credential update karein, test karein, phir old
    public key remove karein.

------------------------------------------------------------------------

# 18. Interview-style summary (English)

A Jenkins Controller manages jobs, pipelines, triggers, scheduling, and
agents. A Jenkins Agent is a worker node that executes the build steps
assigned by the Controller.

In an SSH-based setup, the Controller connects to the Agent using the
Agent's private IP address and SSH port 22. The Controller stores its
private key securely, while the matching public key is added to the
Agent user's `authorized_keys` file. The Controller's `known_hosts` file
stores the Agent's SSH host key so the Controller can verify the remote
host.

After SSH authentication, Jenkins transfers and starts the Remoting
agent process using Java. Once the Agent is online, the Controller can
assign Pipeline stages to it using labels. The Agent executes the
commands and sends console logs and execution status back through the
Jenkins Remoting channel. The Controller displays the build output and
result in the Jenkins UI.

**One-line revision:**

> Controller manages and schedules the Pipeline; Agent executes the
> assigned build steps; Jenkins Remoting carries execution logs and
> status back to the Controller.

------------------------------------------------------------------------

# 19. Sabse important differences --- last-minute revision

  -----------------------------------------------------------------------
  Concept                             Simple meaning
  ----------------------------------- -----------------------------------
  Controller                          Manager

  Agent                               Worker

  Node                                Jenkins mein configured machine;
                                      Agent ek node hota hai

  Pipeline                            Build instructions

  Trigger                             Build kab start hoga

  Label                               Kaunsa Agent select hoga

  Private IP                          VPC ke andar machine ka address

  Public IP                           Internet se reach karne ka address,
                                      if assigned and allowed

  Private key                         Client identity prove karne ka
                                      secret

  Public key                          Matching key jo Agent par authorize
                                      hoti hai

  `authorized_keys`                   Agent par allowed login public keys

  `known_hosts`                       Controller par trusted SSH server
                                      host keys

  `remoting.jar`                      Controller-Agent communication
                                      runtime

  Remote root directory               Agent par Jenkins ka
                                      working/runtime location

  Console Output                      Jenkins UI mein build logs
  -----------------------------------------------------------------------

**Final flow yaad rakho:**

`Git / User Trigger → Controller → Pipeline → Agent Selection → SSH/Remoting → Agent Executes Build → Logs & Status Back → Controller → Jenkins Console Output`
