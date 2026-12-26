# TrueSource Spring Activation Workflow

End-to-end post-sales activation demo covering two Broadcom TrueSource products — **TrueSource Spring Enterprise** (commercial Spring Boot patches and App Advisor upgrade tooling) and **TrueSource Trusted Artifacts** (curated, SLSA-attested open-source software images for RabbitMQ, PostgreSQL, Redis, Kafka, and more).

---

## Customer Discovery

Run these workshops before the demo to understand where the customer is today and surface the pain points TrueSource Spring Enterprise addresses. Each persona has its own discovery guide with categorized questions, follow-up prompts, and a notes table.

| Persona | Products | Focus Areas | Discovery Guide |
|---------|---------|------------|-----------------|
| **CISO / Architect** | Spring Enterprise · Trusted Artifacts | CVE response · OSS and container image security · supply chain and compliance · risk governance | [CISO Discovery](docs/customer-discovery.md#persona-1-ciso--architect) |
| **Platform Admin** | Spring Enterprise · Trusted Artifacts | Artifact and image CVE tracking · container image distribution (RMQ, Postgres, Redis, Kafka) · access control · credential management · ⚠️ CVE dashboard · ⚠️ TrueSource Hub + Artifactory integration · ⚠️ Git deployment | [Platform Admin Discovery](docs/customer-discovery.md#persona-2-platform-admin) |
| **Developer** | Spring Enterprise | CVE awareness tools · Spring Boot upgrade experience and blockers · workflow and confidence · ⚠️ CVE dashboard · ⚠️ TrueSource Hub · ⚠️ Git deployment | [Developer Discovery](docs/customer-discovery.md#persona-3-developer) |

> ⚠️ **WIP sections** in Platform Admin and Developer discovery: CVE dashboard walk-through, TrueSource Hub integration with Artifactory, and Git deployment steps. Placeholder tables are in the discovery doc — details to be added.

> See [Customer Discovery Workshop](docs/customer-discovery.md) for the full workshop guide — per-persona question tables with follow-up prompts, notes columns, RAG status tracking, and an overall discovery summary template to map pain to TrueSource capabilities.

---

## Personas & Workflow

### Who does what

| Persona | Role in this workflow | Start here |
|---------|----------------------|-----------|
| **CISO / Architect** | Evaluates security posture, supply chain risk, and OSS governance | Discovery questions above |
| **Platform Admin** | Configures Artifactory once — developers never touch `packages.broadcom.com` | [Platform Guide](docs/artifactory-setup-guide.md) |
| **Developer** | Runs the upgrade — no Broadcom account, no extra tooling beyond Maven | [Developer Setup Guide](docs/setup-guide.md) |
| **Presenter** | Runs the interactive demo live for a customer | [Live Demo Script](docs/demo-steps.md) |

### What the demo shows

| | |
|--|--|
| **Upgrade path** | Spring Boot 2.7.3 (Java 11) → 4.2.x (Java 17), 9 incremental steps |
| **Visible code change** | `javax.*` → `jakarta.*` migration applied automatically to source files |
| **Platform story** | All commercial recipes and the advisor CLI served from Artifactory — zero direct vendor access for developers |
| **Key message** | One Maven plugin, one command — upgrade runs inside the standard `mvn` workflow |

### Documentation

| Document | Persona | Description |
|----------|---------|-------------|
| [Customer Discovery Workshop](docs/customer-discovery.md) | TSE / Account Team | Post-sales discovery guide — categorized question tables with follow-up prompts for CISO, Platform Admin, and Developer |
| [Platform Guide — Artifactory + TrueSource Spring Enterprise Registry](docs/artifactory-setup-guide.md) | Platform Admin | Configure Artifactory to proxy the TrueSource Spring Enterprise registries — prerequisite for the developer workflow |
| [Developer Setup Guide](docs/setup-guide.md) | Developer | Configure Maven, add the plugin, run upgrades, create PRs — with CLI alternative |
| [Live Demo Script](docs/demo-steps.md) | Presenter | Step-by-step demo walkthrough with talking points and recovery tips |

---

## Technical Demo

### Prerequisites

| Requirement | Who sets it up |
|-------------|---------------|
| JFrog Artifactory with TrueSource Spring Enterprise registry mirror | Platform Admin — see [Platform Guide](docs/artifactory-setup-guide.md) |
| `~/.m2/settings.xml` pointing to Artifactory | Developer (one-time) — see [Developer Setup Guide §2](docs/setup-guide.md#2-configure-maven-to-use-artifactory) |
| GitHub PAT with `repo` scope | Developer (optional — for PR creation in Step 6) |

### Interactive demo (recommended)

One command runs the entire demo. It resets the app automatically, walks through each step with talking points, and waits for **Enter** before running each command so you can narrate to the customer.

```bash
export GIT_TOKEN_FOR_PRS=ghp_your_github_pat   # optional — for PR creation in Step 6
./scripts/spring_app-upgrade-demo.sh
```

#### What the script covers (7 steps)

| Step | What it shows | Key talking point |
|------|--------------|-------------------|
| Prepare | Auto-resets app to Spring Boot 2.7.3 baseline, cleans branches | Always starts clean |
| Step 1 | `pom.xml` at 2.7.3 + `javax.*` imports + plugin declaration | One plugin entry — that's all |
| Step 2 | Maven deps resolving from Artifactory | Platform-managed, dev has zero direct access to packages.broadcom.com |
| Step 3 | Full 9-step upgrade plan | Incremental, predictable, transparent |
| Step 4 | Java 11 → 17 upgrade applied, `git diff` shown | Prerequisite handled automatically |
| Step 5 | Spring Boot 3.0.x + `javax.*` → `jakarta.*` migration, `git diff` shown | The big visible code change |
| Step 6 | Remaining steps + `upgrade/spring-boot-4x` branch created + pushed + PR opened | Fits existing developer workflow |
| Step 7 | App compiles clean on Spring Boot 4.x | Confidence — automated and tested |

#### Branch and PR behaviour in Step 6

| Scenario | What happens |
|----------|-------------|
| Remote + token set | Branch pushed with `--set-upstream`, PR opened via App Advisor |
| Remote set, no token | Branch pushed, manual PR command shown |
| No remote | Local branch created, all commands to push shown |
| Git error on branch create | Error printed with exact recovery commands, demo continues |

### Manual step-by-step

Run commands yourself — always run the reset first:

```bash
./scripts/spring_app-upgrade-demo-reset.sh
```

```bash
# View the upgrade plan
mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'

# Apply step 1 (Java 11 → 17)
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
git --no-pager diff pom.xml

# Apply step 2 (Spring Boot 2.7.x → 3.0.x + javax → jakarta)
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
git --no-pager diff src/

# Apply remaining steps, create branch and push
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --squash=8'
git checkout -b upgrade/spring-boot-4x
git add -A && git commit -m "chore: upgrade Spring Boot 2.7.3 → 4.x via App Advisor"
git push --set-upstream origin upgrade/spring-boot-4x
```

### CLI alternative

The advisor CLI produces identical results without modifying `pom.xml`:

```bash
advisor upgrade-plan get -b mvn
advisor upgrade-plan apply -b mvn
advisor upgrade-plan apply -b mvn --push
```

See [Section 7 — CLI Alternative](docs/setup-guide.md#7-cli-alternative) for install instructions.

### Upgrade workflow overview

```
Spring Boot 2.7.3 (Java 11)  — javax.* imports
         │
         ▼  mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'
   9-step upgrade plan: 2.7.x → 4.2.x
         │
         ▼  upgrade-plan apply  (implicit pre-step)
   Java 11 → 17
         │
         ▼  upgrade-plan apply  (Step 1)
   Spring Boot 2.7.x → 3.0.x
   javax.* → jakarta.*  (automatic source migration)
         │
         ▼  upgrade-plan apply --squash=8  (Steps 2–9)
   Spring Boot 3.1 → 3.2 → 3.3 → 3.4 → 3.5 → 4.0 → 4.1 → 4.2
         │
         ▼  git checkout -b upgrade/spring-boot-4x
         ▼  git push --set-upstream origin upgrade/spring-boot-4x
   GitHub branch visible for review
         │
         ▼  (optional) mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'
   GitHub Pull Request opened via App Advisor
```

All Maven artifacts — commercial upgrade recipes and the advisor CLI binary — are served from your company's Artifactory instance, which mirrors `packages.broadcom.com` via the Spring Enterprise subscription.

### Resetting after the demo

```bash
./scripts/spring_app-upgrade-demo-reset.sh
```

The reset script:
- Switches to `main` branch
- Deletes `upgrade/spring-boot-4x` locally and on remote (if pushed)
- Restores `pom.xml` and all source files from the `demo-start` git tag
- Cleans `target/` and any advisor temp files

---

## Application Overview

| Property | Value |
|----------|-------|
| Spring Boot | 2.7.3 (demo baseline — end of commercial support) |
| Java | 11 (upgraded to 17 by App Advisor) |
| Build tool | Maven |
| API | REST — Books CRUD (`/api/books`) |

The app intentionally uses `javax.validation.*` and `javax.servlet.*` imports so the **javax → jakarta migration** is visibly demonstrated when App Advisor upgrades to Spring Boot 3.x.

### Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/books` | List all books |
| `GET` | `/api/books/{id}` | Get book by ID |
| `POST` | `/api/books` | Add a new book (validated) |
| `DELETE` | `/api/books/{id}` | Delete a book |
| `GET` | `/actuator/health` | Health check |
| `GET` | `/actuator/info` | App info |

### Repository structure

```
tse-activation-workflow/
├── pom.xml                                    # Spring Boot 2.7.3 + tanzu-spring-maven-plugin
├── scripts/
│   ├── spring_app-upgrade-demo.sh             # Interactive demo — 7 steps with prompts
│   └── spring_app-upgrade-demo-reset.sh       # Reset to 2.7.3 baseline + clean branches
├── src/
│   └── main/
│       ├── java/com/broadcom/demo/
│       │   ├── TseActivationWorkflowApplication.java
│       │   ├── BookController.java            # Uses javax.servlet.* + javax.validation.*
│       │   └── Book.java                      # Uses javax.validation.constraints.*
│       └── resources/
│           └── application.properties
└── docs/
    ├── artifactory-setup-guide.md             # Platform admin guide (Artifactory + TrueSource Spring Enterprise)
    ├── setup-guide.md                         # Developer guide (Maven plugin + CLI)
    └── demo-steps.md                          # Live demo script with talking points
```
