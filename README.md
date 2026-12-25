# TSE Activation Workflow — Demo App

A Spring Boot demo application used to showcase the **Broadcom Spring Enterprise** upgrade workflow using JFrog Artifactory and the App Advisor Maven plugin.

The app is intentionally built on **Spring Boot 2.7.3** (end of support) to demonstrate an automated upgrade to Spring Boot 3.x and beyond using App Advisor.

---

## Application Overview

| Property | Value |
|----------|-------|
| Spring Boot | 2.7.3 (demo baseline) |
| Java | 11 (upgraded to 17 by App Advisor) |
| Build tool | Maven |
| API | REST — Books CRUD (`/api/books`) |

### Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/books` | List all books |
| `GET` | `/api/books/{id}` | Get book by ID |
| `POST` | `/api/books` | Add a new book |
| `GET` | `/actuator/health` | Health check |
| `GET` | `/actuator/info` | App info (shows Spring Boot version) |

### Run locally

```bash
mvn spring-boot:run
# App starts on http://localhost:8080

curl http://localhost:8080/api/books
curl http://localhost:8080/actuator/health
```

---

## Documentation

| Document | Description |
|----------|-------------|
| [Developer Setup Guide](docs/setup-guide.md) | Configure Maven, add the plugin, run upgrades, create PRs |
| [Live Demo Script](docs/demo-steps.md) | Step-by-step demo walkthrough with talking points and recovery tips |

---

## Running the Demo

### Prerequisites

- Artifactory is configured with the Spring Enterprise repository mirror (platform team responsibility)
- `~/.m2/settings.xml` points to your Artifactory Maven virtual repository
- GitHub PAT with `repo` scope (for `--push` PR creation)

See [Developer Setup Guide — Section 2](docs/setup-guide.md#2-configure-maven-to-use-artifactory) for the full `settings.xml` template.

---

### Step 1 — Reset to baseline (before every demo run)

```bash
./scripts/demo-reset.sh
```

This restores `pom.xml`, source files, and application properties to the Spring Boot 2.7.3 baseline using the `demo-start` git tag. Run this before every demo to ensure a clean starting state.

---

### Step 2 — Show the upgrade plan

```bash
mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'
```

Shows the full 9-step incremental upgrade path:

```
Projects discovered:
  - spring-boot: 2.7.x → 4.2.x
  - spring-framework: 5.3.x → 7.1.x

Upgrade Plan:
  - Step 1: spring-boot 2.7.x → 3.0.x  +  spring-framework 5.3.x → 6.0.x
  - Step 2: spring-boot 3.0.x → 3.1.x
  - Step 3: spring-boot 3.1.x → 3.2.x  +  spring-framework 6.0.x → 6.1.x
  ...
  - Step 9: spring-boot 4.1.x → 4.2.x  +  spring-framework 7.0.x → 7.1.x
```

---

### Step 3 — Apply the first upgrade step

```bash
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

Then show what changed:

```bash
git diff
```

---

### Step 4 — Apply remaining steps and open a GitHub PR

```bash
export GIT_TOKEN_FOR_PRS=ghp_your_github_pat

mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push --squash=8'
```

This applies steps 2–9, creates a branch, pushes to GitHub, and opens a Pull Request automatically.

```bash
gh pr list   # view the PR
```

---

### CLI alternative

If you prefer not to use the Maven plugin, the advisor CLI produces identical results:

```bash
advisor upgrade-plan get -b mvn
advisor upgrade-plan apply -b mvn --push
```

See [Section 7 — CLI Alternative](docs/setup-guide.md#7-cli-alternative) for install instructions.

---

## Repository Structure

```
tse-activation-workflow/
├── pom.xml                          # Spring Boot 2.7.3 + tanzu-spring-maven-plugin
├── scripts/
│   └── demo-reset.sh                # Reset app to 2.7.3 baseline before each demo
├── src/
│   └── main/
│       ├── java/com/broadcom/demo/
│       │   ├── TseActivationWorkflowApplication.java
│       │   ├── BookController.java
│       │   └── Book.java
│       └── resources/
│           └── application.properties
└── docs/
    ├── setup-guide.md               # Developer guide for upgrade workflow
    └── demo-steps.md                # Live demo script with talking points
```

---

## Upgrade Workflow Overview

```
Spring Boot 2.7.3 (Java 11)
         │
         ▼  mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'
   9-step upgrade plan generated
         │
         ▼  mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'  (Step 1)
   Spring Boot 2.7.x → 3.0.x  +  Java 11 → 17
         │
         ▼  mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'  (Steps 2–9)
   Spring Boot 3.0 → 3.1 → 3.2 → 3.3 → 3.4 → 3.5 → 4.0 → 4.1 → 4.2
         │
         ▼  --push flag
   GitHub Pull Request opened automatically
```

All Maven artifacts — including the commercial upgrade recipes and the advisor CLI binary — are served from your company's Artifactory instance, which mirrors `packages.broadcom.com` via the Spring Enterprise subscription.

---

## Resetting After the Demo

```bash
# One command — restores pom.xml and source files to 2.7.3 baseline
./scripts/demo-reset.sh

# Optional: close the PR created during the demo
gh pr close <pr-number> --delete-branch
```
