# Customer Discovery Workshop — TrueSource Spring Enterprise & TrueSource Trusted Artifacts

> **Purpose:** Post-sales technical discovery guide for TSEs. Use these questions in customer workshops to understand current practices, surface pain points, and shape the demo and activation plan across three personas.  
> **Products covered:**  
> - **TrueSource Spring Enterprise** — commercial Spring Boot/Framework patch releases, App Advisor automated upgrade tooling  
> - **TrueSource Trusted Artifacts** — curated, SLSA-attested, regularly patched open-source software images (RabbitMQ, PostgreSQL, Redis, Kafka, Nginx, and more) based on Bitnami  
> **Format:** Run as a workshop with the relevant stakeholder(s) present, or use per-persona during separate discovery sessions.  
> **Output:** Completed notes feed directly into demo customization, activation scoping, and success criteria definition.

---

## How to Use This Guide

1. **Pick the right persona** — run the CISO section with security leadership, Platform Admin with the infra/DevOps team, Developer with an engineering lead or senior developer.
2. **Ask one category at a time** — let the customer talk. The follow-up prompts help you go deeper when an answer is vague.
3. **Capture notes in the table** — use the Notes column to record verbatim pain, tools named, team names, and numbers (counts, SLA targets, incident dates).
4. **Flag red/amber/green** — mark each category: 🔴 active pain, 🟡 awareness gap, 🟢 already solved.
5. **Use the Discovery Summary** at the end to map pain to TrueSource capabilities before the demo.

---

## Persona 1: CISO / Architect

**Who to invite:** CISO, VP/Director of Security, Enterprise Architect, Security Architect  
**Session length:** 45–60 minutes  
**Goal:** Understand organizational risk posture, compliance obligations, supply chain maturity, and how security decisions are made and funded.

---

### Category 1: CVE Awareness and Response

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 1 | What tools does your organization use today to track CVEs across your application portfolio — are you on something like Snyk, Black Duck, Mend, Veracode, or JFrog Xray? | Do those tools give you a consolidated dashboard across all services, or is visibility fragmented by team or technology stack? | |
| 2 | When a high-severity CVE hits a widely-used component — Log4Shell-style — how long does it currently take to go from "we know about this" to "every affected workload has the patch in production"? | What is the single biggest bottleneck in that timeline — detection, prioritization, developer bandwidth, or deployment approvals? | |
| 3 | How does your security team find out that a new CVE affects your production systems? | Do you rely on tool alerts, NVD feeds, vendor advisories, or does it typically surface from a developer or a third-party audit first? | |

---

### Category 2: Open Source Software and Container Image Security

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 4 | Beyond Java frameworks, how do you manage CVE exposure across the open-source middleware your applications depend on — components like RabbitMQ, PostgreSQL, Redis, Kafka, or Nginx? | Do you have the same level of visibility and SLA for patching those as you do for application code, or are they a blind spot? | |
| 5 | When your teams pull container images for middleware — a PostgreSQL image for a database, a RabbitMQ image for messaging, a Redis image for caching — do you know where those images come from and whether they are regularly patched? | Who owns remediation when a critical CVE is found in one of those images — the platform team, the application team, or nobody clearly? | |
| 6 | Do you have a standard for which image sources your teams are approved to use — official Docker Hub, Bitnami curated images, Red Hat UBI-based, or internally built? | Is that standard enforced by policy or tooling, or is it advisory and largely ignored in practice? | |
| 7 | How do you currently get visibility into CVEs in the base OS layers of the container images running in your environment? | Are images scanned at build time, at the registry, or at runtime — and who actually acts on those findings? | |

---

### Category 3: Software Supply Chain and Compliance

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 8 | Do you have a software bill of materials (SBOM) for both your application code and the container images it runs alongside? | If a regulator asked today which versions of PostgreSQL or RabbitMQ are running in production, how quickly could you produce that answer? | |
| 9 | How do you currently handle the gap between when an open-source project reaches end-of-life and when your teams have fully migrated off it? | Do you have a commercial support arrangement for any of those components, or are they running on unsupported upstream versions? | |
| 10 | Are there compliance frameworks driving your software security requirements — PCI-DSS, SOC 2, FedRAMP, DORA, or internal standards? | How does unsupported or unpatched open-source software in production get treated in those audits — is it a finding, a risk acceptance, or is it not checked at all? | |

---

### Category 4: Risk and Governance

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 11 | What is your governance model for which versions of open-source frameworks and images are approved for production use? | Is there a central policy enforced by tooling, an advisory list teams are expected to follow, or is it left to each team to decide? | |
| 12 | When you look at the cost of commercial software subscriptions versus the risk of running unsupported or unpatched open-source components, how does that trade-off conversation land with your leadership? | Is security risk quantified financially, or is it still treated as a qualitative concern when budget decisions are made? | |

---

### CISO Discovery Summary

| Category | RAG Status | Key Pain Captured | TrueSource Capability |
|----------|-----------|------------------|----------------------|
| CVE Awareness and Response | | | **TrueSource Spring Enterprise** — commercial CVE patches for Spring Boot/Framework on a defined SLA, ahead of OSS releases |
| OSS and Container Image Security | | | **TrueSource Trusted Artifacts** — curated, regularly patched Bitnami-based images for RabbitMQ, PostgreSQL, Redis, Kafka, Nginx |
| Software Supply Chain and Compliance | | | SLSA level-3 attestations, SBOM-ready artifacts, commercial EOL coverage for both Spring and middleware images |
| Risk and Governance | | | Centrally governed distribution via Artifactory — single control plane for Spring artifacts and Trusted Artifact images |

---

---

## Persona 2: Platform Admin

**Who to invite:** Platform Engineer, DevOps/SRE Lead, Artifact Repository Admin, Infrastructure Architect  
**Session length:** 45–60 minutes  
**Goal:** Understand artifact and image pipeline maturity, CVE scanning integration, patch distribution workflow, and how the platform team governs what software versions reach developers.

---

### Category 1: CVE Tracking and Artifact Security

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 1 | Do you have a vulnerability scanning tool integrated with your artifact repository — for example JFrog Xray, Snyk Container, or Black Duck? | Does it automatically flag CVEs in both the Maven artifacts and container images your teams are pulling, or is scanning a separate manual step? | |
| 2 | When a CVE is found in a component that multiple teams are actively using — a Spring Boot version, a PostgreSQL image, a RabbitMQ image — what does your remediation workflow look like? | Do you block the vulnerable artifact in the repo, notify teams, raise a ticket in JIRA or ServiceNow, or some combination? | |
| 3 | How do you get visibility into which teams and applications are pulling which versions of a given component from your repository? | Do you have usage dashboards showing who is on a vulnerable version, or is that visibility not currently available? | |

---

### Category 2: Container Image and Middleware Distribution

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 4 | How do your teams currently get container images for open-source middleware like RabbitMQ, PostgreSQL, Redis, or Kafka? | Do they pull directly from Docker Hub or Bitnami, do you mirror them in an internal registry, or do you build and maintain your own images? | |
| 5 | Do you have a container image registry — such as Artifactory, Harbor, or Amazon ECR — where teams are expected to pull images from, similar to how you proxy Maven artifacts? | Or is container image governance a gap compared to your artifact management maturity? | |
| 6 | Do you use curated image distributions like Bitnami for your middleware components, or upstream official images? | Are you aware of the differences in patching cadence, CVE coverage, and provenance guarantees between curated images and official upstream images? | |
| 7 | When a new CVE is published for an image you are distributing internally — say a PostgreSQL 15 image with a known exploit — what is your process for getting teams moved to a patched version? | Do you have the ability to block the vulnerable image at the registry level, or can teams still pull it after the CVE is known? | |
| 8 | How do you ensure that the images in your internal registry stay current? | Is there a scheduled pull from upstream with automated scanning and re-signing, or is it manual and reactive when a CVE is reported? | |

---

### Category 3: Access Control and Patch Distribution

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 9 | How do your development teams currently get access to commercial or licensed Maven artifacts? | Do you have a central repository like Artifactory or Nexus routing everything, or do developers pull directly from vendor registries like `packages.broadcom.com`? | |
| 10 | Do you have policies around what external registries developers or CI pipelines are allowed to reach directly? | Are those policies enforced at the network level, by repository configuration, or on the honor system? | |
| 11 | When a commercial vendor releases a security patch — a patched Spring Boot version or a patched Bitnami image — how long does it take for that patch to be available to your developers? | Who is responsible for making that happen, and is there an SLA attached to it? | |

---

### Category 4: Credential and Token Management

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 12 | How do you currently manage credentials and tokens for vendor artifact and image registries? | Are they stored per-developer, in CI pipeline secrets, or centrally in something like HashiCorp Vault or AWS Secrets Manager? | |
| 13 | Are any of your build or runtime environments air-gapped or in a restricted network segment where outbound access to vendor registries is blocked? | If so, how do teams there get access to commercial security patches and curated images today? | |

---

### Category 5: CVE Dashboard — Demo Walk-through

> ⚠️ **WIP — details to be added.** This section will cover how to show the TrueSource CVE dashboard to the platform team during the discovery session, demonstrating CVE visibility across Spring Boot application dependencies managed through Artifactory.

| # | Topic | Demo Step | Notes |
|---|-------|-----------|-------|
| 1 | Show CVE dashboard overview for Spring Boot application artifacts | _TBD — TrueSource Hub CVE dashboard walk-through_ | |
| 2 | Show which teams/apps are pulling a vulnerable Spring Boot version | _TBD_ | |
| 3 | Show affected version list and patched version availability for Spring artifacts | _TBD_ | |
| 4 | Show Artifactory integration — block policy triggered by CVE score on Maven artifacts | _TBD_ | |

---

### Category 6: TrueSource Hub — Spring Application Management

> ⚠️ **WIP — details to be added.** TrueSource Hub is a Spring-focused platform for managing Spring Boot applications — a targeted subset of Tanzu Hub. It includes Spring Application Management and an embedded Postgres database; it does not include observability, log management, or AI assistance. The integration with Artifactory and CVE dashboard capabilities are **not yet documented** in TechDocs — verify before demoing.  
> 📖 Reference: [TrueSource Hub Features](https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/hub-for-truesource-features-hub-for-truesource.html)

| # | Topic | Demo Step | Notes |
|---|-------|-----------|-------|
| 1 | TrueSource Hub overview — Spring Application Management platform | _TBD — verify scope against TechDocs_ | |
| 2 | Spring-focused workflows available in Hub vs full Tanzu Hub | _TBD_ | |
| 3 | Connecting Hub to Artifactory for artifact distribution | _TBD — not yet documented, verify with product team_ | |
| 4 | Verifying Spring Enterprise Maven artifacts resolve via Hub → Artifactory | _TBD — refer to [Artifactory Setup Guide](artifactory-setup-guide.md)_ | |

---

### Category 7: Git Deployment Steps

> ⚠️ **WIP — details to be added.** This section will cover deployment workflow steps shown to the platform admin — from TrueSource artifact pull through to deploying a patched version to staging/production via Git-based pipelines.

| # | Topic | Demo Step | Notes |
|---|-------|-----------|-------|
| 1 | Pipeline configuration to pull from Artifactory virtual repo | _TBD_ | |
| 2 | Branch / tag strategy for deploying patched versions | _TBD_ | |
| 3 | Approval gate before promoting to production | _TBD_ | |

---

### Platform Admin Discovery Summary

| Category | RAG Status | Key Pain Captured | TrueSource Capability |
|----------|-----------|------------------|----------------------|
| CVE Tracking and Artifact Security | | | JFrog Xray integration, block-on-CVE policy support for Spring Boot Maven artifacts |
| Container Image and Middleware Distribution | | | **TrueSource Trusted Artifacts** — curated Bitnami-based images for RabbitMQ, PostgreSQL, Redis, Kafka distributed via internal Artifactory |
| Access Control and Patch Distribution | | | Single Artifactory virtual repo — one URL proxying both **TrueSource Spring Enterprise** Maven artifacts and **TrueSource Trusted Artifacts** images |
| Credential and Token Management | | | One Broadcom registry token covers all TrueSource registries — Spring Enterprise and Trusted Artifacts |
| CVE Dashboard | | | _WIP_ |
| TrueSource Hub Integration with Artifactory | | | _WIP_ |
| Git Deployment Steps | | | _WIP_ |

---

---

## Persona 3: Developer

**Who to invite:** Senior Developer, Engineering Lead, Tech Lead, Application Architect  
**Session length:** 30–45 minutes  
**Goal:** Understand CVE awareness in the daily workflow, the lived experience of Spring Boot upgrades, security patch pressure, and what trustworthy automated tooling looks like from the developer's perspective.

---

### Category 1: CVE Awareness and Dependency Tracking

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 1 | How do you currently find out that a CVE affects one of your Spring Boot dependencies? | Do you have a tool like Dependabot, Snyk, OWASP Dependency Check, or Renovate Bot running against your repos, or does it typically come from a security team alert or a colleague? | |
| 2 | When a CVE alert does surface, what does your triage process look like? | Do you have a dashboard showing severity, affected versions, and fix availability — or is it a manual investigation each time to understand the blast radius and what version you need to move to? | |
| 3 | How does a security-driven upgrade land in your sprint? | Does it come through as a ticket from the security team with a deadline, does it get raised in a code scan report, or is it left to developers to self-identify and prioritize? | |

---

### Category 2: Upgrade Experience and Blockers

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 4 | What versions of Spring Boot are your services currently running — and when you look across your portfolio, do you have a clear picture of which ones are past OSS end-of-life or approaching it? | Is that visibility something you actively maintain, or would it take investigation to answer? | |
| 5 | When was the last time you upgraded Spring Boot in a production service — how long did it take end-to-end? | What was the part that slowed you down the most — dependency conflicts, the javax → jakarta migration, test failures, or getting sign-off? | |
| 6 | Have you hit the javax → jakarta namespace migration yet? | How did you handle the source code changes — manually find-and-replace, a migration tool, or did you deliberately stay on Spring Boot 2.x to avoid it? | |

---

### Category 3: Confidence and Workflow Fit

| # | Question | Key Follow-up | Customer Notes |
|---|----------|---------------|----------------|
| 7 | When you do a framework upgrade, how do you validate nothing broke? | Do you have enough automated test coverage to feel confident, or is there manual testing involved before you open a PR? | |
| 8 | If a tool produced a full upgrade diff — `pom.xml` changes plus source file migrations — and the build passed cleanly, would that be enough to open a PR? | Or would you need something else before you could hand it to a reviewer — a changelog, a list of CVEs fixed, approval from someone? | |

---

### Category 4: CVE Dashboard — Demo Walk-through

> ⚠️ **WIP — details to be added.** This section will cover how to show the TrueSource CVE dashboard to the developer — demonstrating how a developer can see which of their Spring Boot application dependencies have CVEs, what the fix version is, and how App Advisor maps that directly to an upgrade step.

| # | Topic | Demo Step | Notes |
|---|-------|-----------|-------|
| 1 | Show developer-facing CVE view for a Spring Boot application | _TBD — TrueSource Hub / App Advisor CVE report_ | |
| 2 | Show CVE-to-upgrade-step mapping (which App Advisor step fixes which CVE) | _TBD_ | |
| 3 | Show before/after: CVE count in Spring Boot dependencies before and after applying App Advisor steps | _TBD_ | |

---

### Category 5: TrueSource Hub — Spring Application Management

> ⚠️ **WIP — details to be added.** TrueSource Hub provides Spring Application Management — a focused subset of Tanzu Hub sized for Spring workflows. Developer-facing Hub features (upgrade recipe discovery, entitlement visibility, CVE mapping) are **not yet documented** in TechDocs — verify with the product team before demoing.  
> 📖 Reference: [TrueSource Hub Features](https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/hub-for-truesource-features-hub-for-truesource.html)

| # | Topic | Demo Step | Notes |
|---|-------|-----------|-------|
| 1 | TrueSource Hub overview — Spring Application Management for developers | _TBD — verify scope against TechDocs_ | |
| 2 | Available Spring Boot patches and upgrade recipes visible in Hub | _TBD — verify capability with product team_ | |
| 3 | How developer accesses Hub (entitlement, login, no direct Broadcom registry access needed) | _TBD_ | |

---

### Category 6: Git Deployment Steps

> ⚠️ **WIP — details to be added.** This section will cover the end-to-end Git workflow shown to the developer — from running App Advisor to creating a branch, opening a PR, and getting the patched version deployed via the standard pipeline.

| # | Topic | Demo Step | Notes |
|---|-------|-----------|-------|
| 1 | App Advisor applies upgrade → `git diff` shows all changes | _Covered in demo script Step 4 and 5_ | |
| 2 | Create branch + commit upgrade changes | _Covered in demo script Step 6_ | |
| 3 | Push branch + open PR via App Advisor or `gh` CLI | _Covered in demo script Step 6_ | |
| 4 | Pipeline picks up branch → build + test → deploy to staging | _TBD_ | |

---

### Developer Discovery Summary

| Category | RAG Status | Key Pain Captured | TrueSource Capability |
|----------|-----------|------------------|----------------------|
| CVE Awareness and Dependency Tracking | | | **TrueSource Spring Enterprise** — App Advisor generates a CVE-aware upgrade plan, identifies affected steps automatically |
| Upgrade Experience and Blockers | | | Incremental 9-step upgrade path, automatic javax → jakarta source migration, all via standard `mvn` command |
| Confidence and Workflow Fit | | | Full diff output, clean build validation, branch + PR creation — fits existing developer Git workflow |
| CVE Dashboard | | | _WIP_ |
| TrueSource Hub Integration | | | _WIP_ |
| Git Deployment Steps | | | _WIP — branch → PR → pipeline deploy_ |

---

---

## Overall Discovery Summary

Use this table after completing all three persona sessions to map the customer's top pain points to TrueSource capabilities before building the demo or proposal.

| Pain Point | Persona | Severity | TrueSource Capability |
|-----------|---------|----------|-----------------------|
| | | 🔴 / 🟡 / 🟢 | |
| | | 🔴 / 🟡 / 🟢 | |
| | | 🔴 / 🟡 / 🟢 | |
| | | 🔴 / 🟡 / 🟢 | |
| | | 🔴 / 🟡 / 🟢 | |

**Recommended next step:**
- [ ] Customize demo to lead with the highest-severity pain found above
- [ ] Identify which personas need to be in the demo room
- [ ] Confirm Artifactory is already in place or plan platform setup first
- [ ] Loop in account team with discovery summary before proposal

---

## Reference

| Document | Description |
|----------|-------------|
| [Platform Guide — Artifactory + TrueSource Spring Enterprise Registry](artifactory-setup-guide.md) | Platform Admin setup steps — configure Artifactory to proxy TrueSource registries |
| [Developer Setup Guide](setup-guide.md) | Developer setup — Maven configuration, plugin setup, upgrade commands |
| [Live Demo Script](demo-steps.md) | Presenter guide — step-by-step demo walkthrough with talking points |

### Official TechDocs

| Resource | Link |
|----------|------|
| TrueSource Hub Features | [hub-for-truesource-features](https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/hub-for-truesource-features-hub-for-truesource.html) |
| Artifactory Repository Administrators Guide | [guide-artifact-repository-administrators](https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/guide-artifact-repository-administrators.html#adding-remote-repository-in-artifactory) |
| Broadcom Support Portal (registry token) | [support.broadcom.com](https://support.broadcom.com) |
