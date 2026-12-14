# DevOps Maven Build Lab

Beginner-friendly Java + Maven project for VS Code, GitHub and Jenkins practice.

## First, the correct big picture

Developer writes Java source code and project requirements. The `pom.xml` tells Maven about the project, Java version, dependencies and build plugins. A DevOps/Jenkins pipeline checks out the code and runs Maven to validate, compile, test and package it. The generated JAR is the **build artifact**. Jenkins can archive that artifact, and a separate deployment step can release it to an application server.

## Flow diagram

```mermaid
flowchart TD
    A[Developer writes Java source] --> B[pom.xml defines project and build configuration]
    B --> C[Push source code to GitHub]
    C --> D[Jenkins checks out repository on agent]
    D --> E[mvn clean package]
    E --> F[clean removes previous generated target output]
    F --> G[validate checks project structure and required information]
    G --> H[compile converts Java source to .class files]
    H --> I[test runs automated unit tests]
    I --> J[package creates JAR]
    J --> K[target/app-version.jar]
    K --> L[JAR is the build artifact]
    L --> M[Jenkins archiveArtifacts stores a copy with the build]
    M --> N[Separate optional application deployment stage]
    N --> O[Application server / EC2]
```

## Folder structure

```text
devops-maven-build-lab/
├── pom.xml
├── Jenkinsfile
├── README.md
├── .gitignore
└── src/
    ├── main/
    │   └── java/com/example/devops/App.java
    └── test/
        └── java/com/example/devops/AppTest.java
```

Maven creates `target/` when a build runs. It is generated output, so it is not included in this source project and is ignored by Git.

## What is an artifact?

An **artifact** is a general name for a file produced by a build. In this project, Maven produces this JAR:

```text
target/devops-maven-build-lab-1.0.0.jar
```

So, in this project:
- **JAR file** = the build artifact.
- **Archive artifact** = Jenkins stores a copy of that JAR with the Jenkins build record.
- **Deploy artifact** = a separate release action sends/places the JAR on a target environment and configures/runs the application.

Archiving does not deploy or run the application.

## Maven commands: exact meaning

Run commands from the project root, the folder containing `pom.xml`.

| Command | Meaning |
|---|---|
| `mvn clean` | Deletes generated build output, normally `target/`. It does not delete your Java source code. |
| `mvn validate` | Checks that the project is correctly formed and required project information is available. It is not a complete code-quality scan. |
| `mvn compile` | Compiles main Java source files into `.class` files under `target/classes/`. |
| `mvn test` | Runs unit tests. Test reports are usually under `target/surefire-reports/`. |
| `mvn package` | Runs earlier default lifecycle phases and packages the project as a JAR, under `target/`. |
| `mvn install` | Runs earlier phases and copies the artifact into the local Maven repository, usually `~/.m2/repository`. It does not install/run the application on an EC2 server. |
| `mvn deploy` | Runs earlier phases and publishes the artifact to a configured remote Maven repository, such as Nexus or Artifactory. It does not automatically deploy/run the application on an application server. |

Important:
- `clean` belongs to Maven's separate clean lifecycle.
- `validate`, `compile`, `test`, `package`, `install` and `deploy` are phases of Maven's default lifecycle.
- Running a later default lifecycle phase also runs the earlier phases first.
- `mvn clean package` means: clean old generated output, then run the default lifecycle up to package.
- `mvn deploy` in Maven means publish to a remote **artifact repository**. Application deployment is a separate DevOps pipeline action.

## Run locally in VS Code

Prerequisites:
- JDK 17 installed
- Maven installed
- Git installed

Open this folder in VS Code. Open its terminal and make sure terminal path is this project root (where `pom.xml` exists).

Check tools:

```bash
java -version
mvn -version
git --version
```

Run each phase to learn:

```bash
mvn clean
mvn validate
mvn compile
mvn test
mvn package
```

Or run the combined build:

```bash
mvn clean package
```

Check generated files:

```bash
ls target
```

Expected JAR:

```text
target/devops-maven-build-lab-1.0.0.jar
```

Run the sample class directly:

```bash
java -cp target/classes com.example.devops.App
```

Expected output:

```text
Hello, DevOps learner! Maven build is ready.
```

This sample JAR is a normal JAR, not a self-contained/uber JAR. The example above runs the compiled class from the classpath.

## Where does target/ get created?

`target/` is created in the project workspace on the machine where Maven executes.

- Run Maven on your Windows laptop: `target/` is in your local project folder.
- Jenkins runs Maven on a Linux agent: `target/` is in that agent's Jenkins workspace.
- The JAR does not automatically appear on your laptop or controller. Jenkins can archive it, or a pipeline can copy/publish it elsewhere.

## Jenkins pipeline

The included `Jenkinsfile` does these steps:

1. Checkout — get source code from the configured Git repository.
2. Build, Test and Package — run `mvn clean package`.
3. Archive Build Artifact — store `target/*.jar` with the Jenkins build.

The pipeline's `archiveArtifacts` step is deliberately named **Archive Build Artifact**. It stores the JAR in Jenkins; it does not deploy the application.

To deploy to EC2 or another server, add a separate deployment stage. That stage needs a real server address, secure credentials, network access, a destination directory, and a service/startup procedure. The optional example in the Jenkinsfile is commented out and must be adapted before use.

## GitHub upload

Create an empty GitHub repository named `devops-maven-build-lab`, then run these commands from this project folder:

```bash
git init
git add .
git commit -m "Add DevOps Maven Build Lab"
git branch -M main
git remote add origin https://github.com/OWNER/devops-maven-build-lab.git
git push -u origin main
```

Replace `OWNER` with your GitHub username. Do not commit passwords, access tokens, private keys or cloud credentials.

## Remember these four terms

1. **JAR**: a Java archive file produced by packaging.
2. **Artifact**: general term for a build output; here, the JAR is the artifact.
3. **Archive**: keep a copy of the artifact with a Jenkins build.
4. **Application deployment**: release the artifact to a server/environment and run it.
