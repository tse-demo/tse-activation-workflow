# TrueSource Spring Activation Workflow

End-to-end TrueSource Spring Enterprise demo — from customer discovery through platform setup to developer-facing Spring Boot upgrade using Broadcom App Advisor and JFrog Artifactory.

---

## Customer Discovery

Use these questions before the demo to understand where the customer is today and surface pain points that TrueSource Spring Enterprise addresses.

---

### CISO / Architect

Strategic questions about how the organization manages security risk across the full open-source software estate — not just application frameworks, but middleware, container images, and databases too. Not about configuration, but about how the organization governs, tracks, and responds to risk at scale.

#### CVE Awareness and Response

1. What tools does your organization use today to track CVEs across your application portfolio — are you on something like Snyk, Black Duck, Mend (WhiteSource), Veracode, or JFrog Xray, and do those tools give you a consolidated dashboard across all services or is visibility fragmented by team or technology stack?
2. When a high-severity CVE hits a widely-used component — Log4Shell-style, affecting every Java service — how long does it currently take to go from "we know about this" to "every affected workload has the patch in production"? What is the single biggest bottleneck in that timeline?
3. How does your security team find out that a new CVE affects your production systems — do you rely on tool alerts, NVD feeds, vendor advisories, or does it typically surface from a developer or a third-party audit first?

#### Open Source Software and Container Image Security

4. Beyond Java frameworks, how do you manage CVE exposure across the open-source middleware your applications depend on — components like RabbitMQ, PostgreSQL, Redis, Kafka, or Nginx — and do you have the same level of visibility and SLA for patching those as you do for application code?
5. When your teams pull container images for middleware — a PostgreSQL image for a database, a RabbitMQ image for messaging, a Redis image for caching — do you know where those images originate, whether they are regularly patched, and who owns remediation when a critical CVE is found in one of them?
6. Do you have a standard for which image sources your teams are approved to use — official Docker Hub images, Bitnami curated images, Red Hat UBI-based, or internally built — and is that standard enforced by policy or tooling, or is it advisory?
7. How do you currently get visibility into CVEs in the base OS layers of the container images running in your environment — are images scanned at build time, at the registry, or at runtime, and who acts on those findings?

#### Software Supply Chain and Compliance

8. Do you have a software bill of materials (SBOM) for both your application code and the container images it runs alongside — and if a regulator asked today which versions of PostgreSQL or RabbitMQ are running in production, how quickly could you produce that answer?
9. How do you currently handle the gap between when an open-source project reaches end-of-life and when your teams have fully migrated off it — do you have a commercial support arrangement for any of those components, or are they running on unsupported upstream versions?
10. Are there compliance frameworks driving your software security requirements — PCI-DSS, SOC 2, FedRAMP, DORA, or internal standards — and if so, how does unsupported or unpatched open-source software in production get treated in those audits?

#### Risk and Governance

11. What is your governance model for which versions of open-source frameworks and images are approved for production use — is there a central policy enforced by tooling, an advisory list teams are expected to follow, or is it left to each team to decide?
12. When you look at the cost side of commercial software subscriptions versus the risk of running unsupported or unpatched open-source components across your stack, how does that trade-off conversation land with your leadership — is security risk quantified financially, or is it still treated as a qualitative concern?

---

### Platform Admin

Questions about CVE visibility in the artifact and image pipeline, scanning integration, patch distribution, and how the platform team controls what software versions reach developers — across both Maven artifacts and container images.

#### CVE Tracking and Artifact Security

1. Do you have a vulnerability scanning tool integrated with your artifact repository — for example JFrog Xray, Snyk Container, or Black Duck — and does it automatically flag CVEs in the Maven artifacts and container images your teams are pulling, or is scanning a separate manual step?
2. When a CVE is found in a component that multiple teams are actively using — a Spring Boot version, a PostgreSQL image, a RabbitMQ image — what does your current remediation workflow look like? Do you block the vulnerable artifact in the repo, notify teams, raise a ticket in JIRA or ServiceNow, or some combination?
3. How do you get visibility into which teams and applications are pulling which versions of a given component from your repository — do you have usage dashboards showing who is on a vulnerable version, or is that visibility not currently available?

#### Container Image and Middleware Distribution

4. How do your teams currently get container images for open-source middleware like RabbitMQ, PostgreSQL, Redis, or Kafka — do they pull directly from Docker Hub or Bitnami, do you mirror them in an internal registry, or do you build your own images?
5. Do you have a container image registry — such as Artifactory, Harbor, or Amazon ECR — where teams are expected to pull images from, similar to how you proxy Maven artifacts? Or is there a gap in governance there compared to your artifact management maturity?
6. Do you use curated image distributions like Bitnami for your middleware components, or upstream official images — and are you aware of the differences in patching cadence, CVE coverage, and provenance guarantees between them?
7. When a new CVE is published for an image you are distributing internally — say a PostgreSQL 15 image with a known exploit — what is your process for getting teams moved to a patched version, and do you have the ability to block the vulnerable image at the registry level?
8. How do you ensure that the images in your internal registry stay current — is there a scheduled pull from upstream with automated scanning, or is it manual and reactive when a CVE is reported?

#### Access Control and Patch Distribution

9. How do your development teams currently get access to commercial or licensed Maven artifacts — do you have a central repository like Artifactory or Nexus routing everything, or do developers pull directly from vendor registries like `packages.broadcom.com`?
10. Do you have policies around what external registries developers or CI pipelines are allowed to reach directly — and are those policies enforced at the network level, by repository configuration, or on the honor system?
11. When a commercial vendor releases a security patch — say Broadcom releases a patched Spring Boot version or a patched Bitnami image — how long does it take for that patch to be available to your developers, and who is responsible for making that happen?

#### Credential and Token Management

12. How do you currently manage credentials and tokens for vendor artifact and image registries — are they stored per-developer, in CI pipeline secrets, or centrally in something like HashiCorp Vault or AWS Secrets Manager?
13. Are any of your build or runtime environments air-gapped or in a restricted network segment where outbound access to vendor registries is blocked — and if so, how do teams there get access to commercial security patches and curated images today?

---

### Developer

Questions about CVE awareness in the daily workflow, the lived experience of Spring Boot upgrades, security patch pressure from the team, and what trustworthy tooling looks like from the developer's perspective.

#### CVE Awareness and Dependency Tracking

1. How do you currently find out that a CVE affects one of your Spring Boot dependencies — do you have a tool like Dependabot, Snyk, OWASP Dependency Check, or Renovate Bot running against your repos, or does it typically come from a security team alert or a colleague?
2. When a CVE alert does surface, what does your triage process look like — do you have a dashboard showing severity, affected versions, and fix availability, or is it a manual investigation each time to understand the blast radius and what version you need to move to?
3. How does a security-driven upgrade land in your sprint — does it come through as a ticket from the security team with a deadline, does it get raised in a code scan report, or is it left to developers to self-identify and prioritize?

#### Upgrade Experience and Blockers

4. What versions of Spring Boot are your services currently running — and when you look across your portfolio, do you have a clear picture of which ones are past OSS end-of-life or approaching it?
5. When was the last time you upgraded Spring Boot in a production service — how long did it take end-to-end, and what was the part that slowed you down the most — dependency conflicts, the javax → jakarta migration, test failures, or something else?
6. Have you hit the javax → jakarta namespace migration yet? If so, how did you handle the source code changes — manually find-and-replace, a migration tool, or did you deliberately stay on Spring Boot 2.x to avoid it?

#### Confidence and Workflow Fit

7. When you do a framework upgrade, how do you validate nothing broke — do you have enough automated test coverage to feel confident, or is there manual testing involved before you open a PR?
8. If a tool produced a full upgrade diff — `pom.xml` changes plus source file migrations — and the build passed cleanly, would that be enough to open a PR, or would you need something else before you could hand it to a reviewer?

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
