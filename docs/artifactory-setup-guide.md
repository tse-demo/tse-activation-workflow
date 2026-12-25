# Platform Guide: Integrating Artifactory with TrueSource Spring Enterprise Registry

> **Persona:** Platform Administrator / Artifact Repository Administrator  
> **Purpose:** Configure JFrog Artifactory to proxy Broadcom's TrueSource Spring Enterprise registries so development teams can access commercial TrueSource Spring Enterprise artifacts and App Advisor upgrade recipes without direct access to `packages.broadcom.com`.

---

## Table of Contents

1. [Overview](#1-overview)
2. [Prerequisites](#2-prerequisites)
3. [Get Your Registry Token](#3-get-your-registry-token)
4. [Add Remote Repositories](#4-add-remote-repositories)
5. [Create the Maven Virtual Repository](#5-create-the-maven-virtual-repository)
6. [Verify the Setup](#6-verify-the-setup)
7. [Developer Handoff](#7-developer-handoff)
8. [Troubleshooting](#8-troubleshooting)
9. [Reference](#9-reference)

---

## 1. Overview

Broadcom distributes commercial TrueSource Spring Enterprise artifacts (Spring Boot patches, Spring Framework commercial releases, App Advisor upgrade recipes) via `packages.broadcom.com`. Rather than giving every developer a Broadcom account, the platform team configures Artifactory to proxy these repositories centrally.

```
Developer / CI Pipeline
        │
        ▼  all Maven requests
JFrog Artifactory
  maven-virtual  (single URL for developers)
    ├── spring-enterprise-remote        → packages.broadcom.com/artifactory/spring-enterprise/
    ├── tanzu-spring-dependencies-remote→ packages.broadcom.com/artifactory/tanzu-spring-dependencies/
    ├── tanzu-maven-remote              → packages.broadcom.com/artifactory/tanzu-maven/
    └── maven-central-remote            → repo.maven.apache.org/maven2/
        │
        ▼  proxied on demand
packages.broadcom.com  (TrueSource Spring Enterprise subscription)
```

**What each repo contains:**

| Remote Repository | Contents | Required for |
|------------------|----------|-------------|
| `spring-enterprise` | Spring Boot/Framework commercial patch releases, Micrometer | Running Spring Enterprise apps |
| `tanzu-spring-dependencies` | Secure SLSA level-3 artifacts, security patches, dependency BOMs | Dependency management |
| `tanzu-maven` | App Advisor CLI binary, OpenRewrite upgrade recipes | Running App Advisor upgrades |

---

## 2. Prerequisites

- JFrog Artifactory instance (OSS, Pro, or Enterprise) — version 7.x or later
- Artifactory **Platform Administrator** access
- Active Broadcom entitlement — one of:
  - **TrueSource Spring Enterprise** (covers `spring-enterprise` and `tanzu-spring-dependencies`)
  - **Elastic Application Runtime / Tanzu Platform** (covers `tanzu-maven`)
- If your environment restricts outbound traffic, whitelist `packages.broadcom.com` before proceeding

---

## 3. Get Your Registry Token

The Broadcom registry token is the password for all remote repository credentials.

1. Log into the [Broadcom Support Portal](https://support.broadcom.com)
2. Navigate to **My Downloads**
3. Click **Registry Tokens**
4. Generate or copy your token

> **Important:** Tokens expire. If Artifactory starts returning 401 from any TrueSource Spring Enterprise remote repository, regenerate the token and update the credentials on all three remote repos (see [Troubleshooting — Token expired](#token-expired)).

---

## 4. Add Remote Repositories

Create **three separate remote repositories** — one per Broadcom registry path. Repeat the steps below for each.

### How to add a remote repository

1. In Artifactory, go to **Administration → Repositories → Add Repositories → Remote Repository**
2. Select **Maven** as the package type
3. Fill in the fields per the table below
4. Click **Test** to validate the connection — look for a green success response before saving
5. Click **Save & Finish**

---

### Repository 1 — `spring-enterprise-remote`

| Field | Value |
|-------|-------|
| Repository Key | `spring-enterprise-remote` |
| URL | `https://packages.broadcom.com/artifactory/spring-enterprise/` |
| Repository Layout | `maven-2-default` |
| Remote Layout Mapping | `maven-2-default` |
| Username | Your Broadcom Support Portal email |
| Password | Registry token from Step 3 |
| Handle Releases | ✅ Enabled |
| Handle Snapshots | ❌ Disabled |

---

### Repository 2 — `tanzu-spring-dependencies-remote`

| Field | Value |
|-------|-------|
| Repository Key | `tanzu-spring-dependencies-remote` |
| URL | `https://packages.broadcom.com/artifactory/tanzu-spring-dependencies/` |
| Repository Layout | `maven-2-default` |
| Remote Layout Mapping | `maven-2-default` |
| Username | Your Broadcom Support Portal email |
| Password | Registry token from Step 3 |
| Handle Releases | ✅ Enabled |
| Handle Snapshots | ❌ Disabled |

> ⚠️ **Common mistake:** This repo is frequently misconfigured with the `spring-enterprise` URL. The URL must end in `/tanzu-spring-dependencies/` — verify it exactly before saving.

---

### Repository 3 — `tanzu-maven-remote`

| Field | Value |
|-------|-------|
| Repository Key | `tanzu-maven-remote` |
| URL | `https://packages.broadcom.com/artifactory/tanzu-maven/` |
| Repository Layout | `maven-2-default` |
| Remote Layout Mapping | `maven-2-default` |
| Username | Your Broadcom Support Portal email |
| Password | Registry token from Step 3 |
| Handle Releases | ✅ Enabled |
| Handle Snapshots | ❌ Disabled |

> This repository contains the App Advisor CLI binary (`application-advisor-cli-*`) and the OpenRewrite upgrade recipes (`com.vmware.tanzu.spring.recipes.*`) used by the `tanzu-spring-maven-plugin`. It is required for App Advisor upgrade workflows.

---

## 5. Create the Maven Virtual Repository

A virtual repository aggregates all remote repos behind a single URL that developers configure in their `settings.xml`.

1. Go to **Administration → Repositories → Add Repositories → Virtual Repository**
2. Select **Maven** as the package type
3. Configure:

| Field | Value |
|-------|-------|
| Repository Key | `maven-virtual` |
| Repositories (Selected) | `spring-enterprise-remote`, `tanzu-spring-dependencies-remote`, `tanzu-maven-remote`, and your existing Maven Central remote |
| Default Deployment Repository | *(your internal local repo, if applicable)* |

4. Verify all three Spring Enterprise remotes appear in the **Selected** column — not just Available
5. Save

> The order of repositories in the Selected list affects resolution priority. Place Spring Enterprise repos above Maven Central so commercial patch versions take precedence.

---

## 6. Verify the Setup

Run these checks after saving the virtual repository.

### Check 1 — Test each remote repo connection

In Artifactory, open each remote repo → **Test** button → expect green success for all three.

### Check 2 — Resolve a known artifact via curl

```bash
# Should return 200 for all three
curl -s -o /dev/null -w "%{http_code}" \
  "https://YOUR_ARTIFACTORY/artifactory/maven-virtual/com/vmware/tanzu/spring/recipes/rewrite-spring/1.5.5/rewrite-spring-1.5.5.pom" \
  -u admin:YOUR_ARTIFACTORY_PASSWORD
# → 200

curl -s -o /dev/null -w "%{http_code}" \
  "https://YOUR_ARTIFACTORY/artifactory/maven-virtual/com/vmware/tanzu/spring/tanzu-spring-maven-plugin/1.0.2/tanzu-spring-maven-plugin-1.0.2.pom" \
  -u admin:YOUR_ARTIFACTORY_PASSWORD
# → 200

curl -s -o /dev/null -w "%{http_code}" \
  "https://YOUR_ARTIFACTORY/artifactory/maven-virtual/org/springframework/boot/spring-boot/3.3.0/spring-boot-3.3.0.pom" \
  -u admin:YOUR_ARTIFACTORY_PASSWORD
# → 200
```

### Check 3 — Browse the cache

In Artifactory, navigate to **Artifacts → maven-virtual** and confirm that after the curl requests above, the artifact paths appear cached under each remote repo.

---

## 7. Developer Handoff

Once setup is complete, provide developers with:

1. **Artifactory Maven virtual URL:** `https://YOUR_ARTIFACTORY/artifactory/maven-virtual/`
2. **Their Artifactory credentials** (username + password or API key — not the Broadcom registry token)
3. Point them to the [Developer Setup Guide](setup-guide.md) for `settings.xml` configuration

Developers do **not** need a Broadcom account or direct access to `packages.broadcom.com`.

---

## 8. Troubleshooting

### Token expired

**Symptom:** Artifactory returns 401 when proxying from `packages.broadcom.com`, or the **Test** button fails with "401 Unauthorized" on a repo that previously worked.

**Fix:**
1. Log into [support.broadcom.com](https://support.broadcom.com) → My Downloads → Registry Tokens → regenerate
2. In Artifactory, open **each** of the three remote repos and update the Password field with the new token
3. Click **Test** on each — confirm green before saving

> You must update all three repos. Each one authenticates independently.

---

### `tanzu-spring-dependencies-remote` returning 404

**Symptom:** Artifacts from `tanzu-spring-dependencies` path return 404 even though the repo appears connected.

**Root cause:** The repo URL was set to `https://packages.broadcom.com/artifactory/spring-enterprise/` (copied from the first repo) instead of the correct `https://packages.broadcom.com/artifactory/tanzu-spring-dependencies/`.

**Fix:**
1. Open `tanzu-spring-dependencies-remote` in Artifactory
2. Verify the URL field — it must end in `/tanzu-spring-dependencies/`
3. Correct it, click **Test**, save

---

### App Advisor recipes not found (`spring commercial recipes cannot be downloaded`)

**Symptom:** Running `mvn tanzu-spring:advisor` or `advisor upgrade-plan apply` fails with:
```
The Spring commercial recipes can not be downloaded.
Have you configured your Spring Enterprise Maven settings?
```

**Root cause:** The `tanzu-maven-remote` repository is missing from `maven-virtual`.

**Fix:**
1. In Artifactory, open `maven-virtual`
2. Click **Edit**
3. Find `tanzu-maven-remote` in the Available column and move it to Selected
4. Save

---

### Recipes still fail after adding `tanzu-maven-remote` (Maven cache)

**Symptom:** Even after fixing Artifactory, the advisor still fails with "artifact was not found during a previous attempt."

**Root cause:** Maven cached the previous 404 response locally and will not retry until the cache entry expires (default: 24 hours).

**Fix (developer runs this):**
```bash
rm -rf ~/.m2/repository/com/vmware/tanzu/spring/
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

---

### `tanzu-maven-remote` shows only `recipes/` — plugin not found

**Symptom:** Browsing `tanzu-maven-remote` in Artifactory shows only `com/vmware/tanzu/spring/recipes/` cached. The `tanzu-spring-maven-plugin` returns 404.

**Root cause:** The plugin has never been requested through Artifactory yet — it won't appear until a developer first requests it. Artifactory proxies on demand.

**Fix:** Have a developer run:
```bash
mvn help:describe -Dplugin=com.vmware.tanzu.spring:tanzu-spring-maven-plugin:1.0.2
```

After this, Artifactory will cache the plugin JARs and subsequent requests will return 200.

---

### "Artifactory Smart Repository Detected" alert

**Symptom:** Artifactory shows a warning about Smart Remote Repository when saving one of the Spring Enterprise remotes.

**Action:** This is informational. Enabling statistics reporting for Smart Repository is optional and does not affect functionality. You can safely dismiss the alert.

---

### Air-gapped / firewall blocking `packages.broadcom.com`

**Symptom:** All **Test** connections fail with timeout or connection refused.

**Fix:** Whitelist the following outbound HTTPS (port 443) from your Artifactory server:
- `packages.broadcom.com`

If your proxy requires specific IP allowlisting, check Broadcom Support for the current IP ranges.

---

### Pull replication (proactive cache population)

If your Artifactory license supports **Pull Replication** (JFrog Pro or Enterprise), you can configure it to proactively pull TrueSource Spring Enterprise artifacts on a schedule rather than waiting for developer requests to populate the cache. This avoids the first-request slowness seen when developers run App Advisor for the first time.

Configure under: **Administration → Repositories → `spring-enterprise-remote` → Replication**

---

## 9. Reference

| Resource | Link |
|----------|------|
| Official Broadcom Admin Guide | [Artifact Repository Administrators Guide](https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/guide-artifact-repository-administrators.html#adding-remote-repository-in-artifactory) |
| Broadcom Support Portal (token generation) | [support.broadcom.com](https://support.broadcom.com) |
| Spring Enterprise release notes & Javadoc | [enterprise.spring.io](https://enterprise.spring.io) |
| Developer setup guide (this repo) | [setup-guide.md](setup-guide.md) |
| Developer demo script | [demo-steps.md](demo-steps.md) |
