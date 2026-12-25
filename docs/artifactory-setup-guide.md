# Platform Guide: Integrating Artifactory with TrueSource Spring Enterprise Registry

> **Persona:** Platform Administrator / Artifact Repository Administrator  
> **Purpose:** Configure JFrog Artifactory to proxy Broadcom's TrueSource Spring Enterprise registries so development teams can access commercial TrueSource Spring Enterprise artifacts and App Advisor upgrade recipes without direct access to `packages.broadcom.com`.

---

## Table of Contents

1. [Overview](#1-overview)
2. [Prerequisites](#2-prerequisites)
3. [Get Your Registry Token](#3-get-your-registry-token)
4. [Add Remote Repositories](#4-add-remote-repositories)
5. [Add a Local Maven Repository](#5-add-a-local-maven-repository)
6. [Create the Maven Virtual Repository](#6-create-the-maven-virtual-repository)
7. [Verify the Setup](#7-verify-the-setup)
8. [Developer Handoff](#8-developer-handoff)
9. [Troubleshooting](#9-troubleshooting)
10. [Reference](#10-reference)

---

## 1. Overview

Broadcom distributes commercial TrueSource Spring Enterprise artifacts (Spring Boot patches, Spring Framework commercial releases, App Advisor upgrade recipes) via `packages.broadcom.com`. Rather than giving every developer a Broadcom account, the platform team configures Artifactory to proxy these repositories centrally.

```
Developer / CI Pipeline
        │
        ▼  all Maven requests  (~/.m2/settings.xml mirrorOf=*)
JFrog Artifactory
  maven-virtual  (single URL for all developers)
    ├── maven-local                           → internal / deployed artifacts (highest priority)
    ├── spring-enterprise-remote              → packages.broadcom.com/artifactory/spring-enterprise/
    ├── tanzu-spring-dependencies-remote      → packages.broadcom.com/artifactory/tanzu-spring-dependencies/
    ├── tanzu-maven-remote                    → packages.broadcom.com/artifactory/tanzu-maven/
    └── maven-central-remote                  → repo.maven.apache.org/maven2/
        │
        ▼  proxied on demand
packages.broadcom.com  (TrueSource Spring Enterprise subscription)
```

**What each repository contains:**

| Repository | Type | Contents | Required for |
|-----------|------|----------|-------------|
| `maven-local` | Local | Internal artifacts, deployed builds | Internal dependency resolution |
| `spring-enterprise` | Remote | Spring Boot/Framework commercial patch releases, Micrometer | Running Spring Enterprise apps |
| `tanzu-spring-dependencies` | Remote | Secure SLSA level-3 artifacts, security patches, dependency BOMs | Dependency management |
| `tanzu-maven` | Remote | App Advisor CLI binary, OpenRewrite upgrade recipes | Running App Advisor upgrades |
| `maven-central` | Remote | Standard open-source Maven artifacts | General Java development |

---

## 2. Prerequisites

- JFrog Artifactory instance (OSS, Pro, or Enterprise) — version 7.x or later
- Artifactory **Platform Administrator** access
- Active Broadcom entitlement — one of:
  - **TrueSource Spring Enterprise** (covers `spring-enterprise` and `tanzu-spring-dependencies`)
  - **Elastic Application Runtime / Tanzu Platform** (covers `tanzu-maven`)
- If your environment restricts outbound traffic, whitelist `packages.broadcom.com` on port 443 before proceeding

---

## 3. Get Your Registry Token

The registry token is the **password** you will use when authenticating Artifactory's remote repositories against `packages.broadcom.com`. All three remote repos use the same token.

### Step-by-step: generating the token

**1. Sign in to the Broadcom Support Portal**

Go to [https://support.broadcom.com](https://support.broadcom.com) and sign in with your Broadcom customer account — the email address associated with your TrueSource Spring Enterprise entitlement.

**2. Open My Downloads**

In the top navigation bar, click **My Downloads**. This takes you to the product download area where your entitlements are listed.

**3. Navigate to Registry Tokens**

On the My Downloads page, look for one of:
- **Registry Tokens** in the left-hand sidebar, or
- Click your account/profile icon (top-right) → **Profile** → **Registry Tokens** tab

> If you do not see Registry Tokens, your account may not have the required entitlement attached. Contact your Broadcom account team to verify the TrueSource Spring Enterprise subscription is linked to your user account.

**4. Generate or copy your token**

On the Registry Tokens page:
- If a token already exists: click the **copy** icon next to the token value. The token is a long alphanumeric string.
- If no token exists: click **Generate Token** (or **Create New Token**). Confirm any prompts. **Copy the token immediately** — it may not be displayed in full after leaving the page.

**5. Store the token securely**

Paste the token into your team's password manager or secrets vault (e.g., HashiCorp Vault, 1Password, AWS Secrets Manager). You will enter it once per remote repository in Artifactory — after that, Artifactory stores it internally and developers never see it.

> **Token expiry:** Broadcom registry tokens have an expiration date shown on the Registry Tokens page. Set a calendar reminder before it expires. If Artifactory starts returning 401 from any Spring Enterprise remote, the token has likely expired — see [Troubleshooting — Token expired](#token-expired).

---

## 4. Add Remote Repositories

Create **three separate remote repositories** — one per Broadcom registry path. Repeat the steps below for each.

### How to add a remote repository (general steps)

1. In Artifactory, go to **Administration** (gear icon) → **Repositories**
2. Click **Add Repositories** → **Remote Repository**
3. On the package type selection screen, choose **Maven**
4. Fill in the fields per the table in each section below
5. In the **Advanced** tab — verify **Store Artifacts Locally** is **enabled** (this caches artifacts in Artifactory so developers don't hit Broadcom on every build)
6. Click **Test** to validate the connection — look for a green ✅ response before saving
7. Click **Save & Finish**

---

### Repository 1 — `spring-enterprise-remote`

| Field | Value |
|-------|-------|
| Repository Key | `spring-enterprise-remote` |
| URL | `https://packages.broadcom.com/artifactory/spring-enterprise/` |
| Repository Layout | `maven-2-default` |
| Remote Layout Mapping | `maven-2-default` |
| Username | Your Broadcom Support Portal email address |
| Password | Registry token from [Section 3](#3-get-your-registry-token) |
| Handle Releases | ✅ Enabled |
| Handle Snapshots | ❌ Disabled |
| Store Artifacts Locally | ✅ Enabled (default) |

---

### Repository 2 — `tanzu-spring-dependencies-remote`

| Field | Value |
|-------|-------|
| Repository Key | `tanzu-spring-dependencies-remote` |
| URL | `https://packages.broadcom.com/artifactory/tanzu-spring-dependencies/` |
| Repository Layout | `maven-2-default` |
| Remote Layout Mapping | `maven-2-default` |
| Username | Your Broadcom Support Portal email address |
| Password | Registry token from [Section 3](#3-get-your-registry-token) |
| Handle Releases | ✅ Enabled |
| Handle Snapshots | ❌ Disabled |
| Store Artifacts Locally | ✅ Enabled (default) |

> ⚠️ **Most common mistake:** This repo URL is frequently misconfigured with the `spring-enterprise` path (copied from Repository 1). The URL **must** end in `/tanzu-spring-dependencies/` — verify it character-by-character before saving.

---

### Repository 3 — `tanzu-maven-remote`

| Field | Value |
|-------|-------|
| Repository Key | `tanzu-maven-remote` |
| URL | `https://packages.broadcom.com/artifactory/tanzu-maven/` |
| Repository Layout | `maven-2-default` |
| Remote Layout Mapping | `maven-2-default` |
| Username | Your Broadcom Support Portal email address |
| Password | Registry token from [Section 3](#3-get-your-registry-token) |
| Handle Releases | ✅ Enabled |
| Handle Snapshots | ❌ Disabled |
| Store Artifacts Locally | ✅ Enabled (default) |

> This repository contains the `tanzu-spring-maven-plugin` and the OpenRewrite upgrade recipes (`com.vmware.tanzu.spring.recipes.*`) used by App Advisor. It is required for `mvn tanzu-spring:advisor` to work.

---

## 5. Add a Local Maven Repository

A **local repository** in Artifactory is where internally built or deployed artifacts are stored. It also acts as the deployment target for `mvn deploy` and serves as the highest-priority source in the virtual repo so internal artifacts always take precedence over external ones.

### Why you need a local repo

| Without local repo | With local repo |
|-------------------|----------------|
| `mvn deploy` has no internal target | Developers can publish internal libraries to Artifactory |
| Snapshots of internal libs not available | SNAPSHOT versions resolve from local before hitting remote |
| Virtual repo has no deployment target | `maven-virtual` can be configured with a default deployment repo |

### How to create a local repository

1. In Artifactory, go to **Administration** → **Repositories**
2. Click **Add Repositories** → **Local Repository**
3. Select **Maven** as the package type
4. Configure the fields:

| Field | Value |
|-------|-------|
| Repository Key | `maven-local` |
| Repository Layout | `maven-2-default` |
| Handle Releases | ✅ Enabled |
| Handle Snapshots | ✅ Enabled |
| Max Unique Snapshots | `3` (optional — limits how many SNAPSHOT versions are retained per artifact) |

5. Click **Save & Finish**

> **Existing repos:** If your Artifactory instance already has `libs-release-local` and `libs-snapshot-local` (the JFrog default setup), you can use those instead. Reference the existing key name when configuring `maven-virtual` in Section 6.

---

## 6. Create the Maven Virtual Repository

A virtual repository aggregates the local and all remote repos behind a **single URL**. Developers configure only this one URL in their `~/.m2/settings.xml`, and Artifactory handles routing to the correct underlying repository.

### Steps

1. Go to **Administration** → **Repositories**
2. Click **Add Repositories** → **Virtual Repository**
3. Select **Maven** as the package type
4. Set the **Repository Key** to `maven-virtual`
5. Add repositories to the **Selected** list (see ordering below)
6. Set the **Default Deployment Repository** to `maven-local`
7. Click **Save & Finish**

---

### Repository order in `maven-virtual` — critical

The order of repositories in the **Selected** list determines **resolution priority**. When a developer requests an artifact, Artifactory checks repositories top-to-bottom and returns the first match. Order matters when the same artifact coordinate exists in multiple repositories — for example, a commercial Spring Boot patch version exists in `spring-enterprise-remote` but Maven Central only has the open-source version.

**Recommended order (top = highest priority):**

| Priority | Repository | Reason |
|---------|-----------|--------|
| 1 (highest) | `maven-local` | Internal builds always take precedence over any external artifact |
| 2 | `spring-enterprise-remote` | Commercial Spring patches override the equivalent open-source versions on Maven Central |
| 3 | `tanzu-spring-dependencies-remote` | Tanzu dependency BOMs and SLSA-verified artifacts |
| 4 | `tanzu-maven-remote` | App Advisor plugin and upgrade recipes — only exists in this repo |
| 5 (lowest) | `maven-central-remote` | Standard open-source fallback for all other dependencies |

**How to set the order in Artifactory UI:**

After moving all repositories to the **Selected** column:
1. The Selected list displays each repo as a row with a drag handle (≡)
2. Drag `maven-local` to the **top** of the list
3. Drag `spring-enterprise-remote` immediately below it
4. Drag `tanzu-spring-dependencies-remote` below that
5. Drag `tanzu-maven-remote` below that
6. Leave your Maven Central proxy at the **bottom**

> **Why commercial repos go above Maven Central:**  
> TrueSource Spring Enterprise releases commercial patch versions of Spring Boot (e.g., `3.3.5-commercial`) that are not published to Maven Central. When developers use these versions, resolution must succeed from the commercial repo first. Additionally, Broadcom's commercial releases include security patches and SLSA-level attestations that supersede the equivalent open-source artifact — ordering ensures these are served, not silently shadowed by a Maven Central match.

---

### Virtual repository configuration summary

| Field | Value |
|-------|-------|
| Repository Key | `maven-virtual` |
| Repositories (Selected, top to bottom) | `maven-local` → `spring-enterprise-remote` → `tanzu-spring-dependencies-remote` → `tanzu-maven-remote` → `maven-central-remote` |
| Default Deployment Repository | `maven-local` |
| Resolve POM Files from Remote Repositories | ✅ Enabled (default) |

---

## 7. Verify the Setup

Run these checks after saving the virtual repository.

### Check 1 — Test each remote repo connection

In Artifactory, open each remote repo → **Test** button → expect green ✅ for all three. If any fail, check credentials and network connectivity before proceeding.

### Check 2 — Confirm virtual repo repository list and order

Open `maven-virtual` → **Edit** → verify:
- All 5 repositories appear in the **Selected** column (not Available)
- `maven-local` is first in the list
- `spring-enterprise-remote`, `tanzu-spring-dependencies-remote`, `tanzu-maven-remote` are in positions 2–4
- Maven Central proxy is last

### Check 3 — Resolve known artifacts via curl

```bash
ARTIFACTORY_URL="https://YOUR_ARTIFACTORY"
ARTIFACTORY_USER="admin"
ARTIFACTORY_PASS="YOUR_ARTIFACTORY_PASSWORD"

# App Advisor Maven plugin (from tanzu-maven-remote)
curl -s -o /dev/null -w "%{http_code}" \
  "$ARTIFACTORY_URL/artifactory/maven-virtual/com/vmware/tanzu/spring/tanzu-spring-maven-plugin/1.0.2/tanzu-spring-maven-plugin-1.0.2.pom" \
  -u "$ARTIFACTORY_USER:$ARTIFACTORY_PASS"
# → 200

# OpenRewrite recipes (from tanzu-maven-remote)
curl -s -o /dev/null -w "%{http_code}" \
  "$ARTIFACTORY_URL/artifactory/maven-virtual/com/vmware/tanzu/spring/recipes/rewrite-spring/1.5.5/rewrite-spring-1.5.5.pom" \
  -u "$ARTIFACTORY_USER:$ARTIFACTORY_PASS"
# → 200

# Spring Boot commercial release (from spring-enterprise-remote)
curl -s -o /dev/null -w "%{http_code}" \
  "$ARTIFACTORY_URL/artifactory/maven-virtual/org/springframework/boot/spring-boot/3.3.0/spring-boot-3.3.0.pom" \
  -u "$ARTIFACTORY_USER:$ARTIFACTORY_PASS"
# → 200
```

### Check 4 — Browse the cache

In Artifactory, navigate to **Artifacts** → `tanzu-maven-remote` and confirm the requested artifact paths appear. This confirms proxying is working and artifacts are being cached locally in Artifactory.

---

## 8. Developer Handoff

Once setup is complete, provide developers with:

1. **Artifactory Maven virtual URL:** `https://YOUR_ARTIFACTORY/artifactory/maven-virtual/`
2. **Their Artifactory credentials** — username + password or API key (not the Broadcom registry token; developers never need that)
3. Point them to the [Developer Setup Guide](setup-guide.md) for `~/.m2/settings.xml` configuration

The `settings.xml` template developers need:

```xml
<settings>
  <mirrors>
    <mirror>
      <id>company-artifactory</id>
      <mirrorOf>*</mirrorOf>
      <url>https://YOUR_ARTIFACTORY/artifactory/maven-virtual/</url>
    </mirror>
  </mirrors>
  <servers>
    <server>
      <id>company-artifactory</id>
      <username>DEVELOPER_ARTIFACTORY_USERNAME</username>
      <password>DEVELOPER_ARTIFACTORY_PASSWORD_OR_API_KEY</password>
    </server>
  </servers>
</settings>
```

Developers do **not** need a Broadcom account or direct access to `packages.broadcom.com`. All commercial artifacts are served transparently through Artifactory.

---

## 9. Troubleshooting

### Token expired

**Symptom:** Artifactory returns 401 when proxying from `packages.broadcom.com`, or the **Test** button fails with "401 Unauthorized" on a repo that previously worked.

**Fix:**
1. Log into [support.broadcom.com](https://support.broadcom.com) → My Downloads → Registry Tokens → regenerate
2. In Artifactory, open **each** of the three remote repos and update the **Password** field with the new token
3. Click **Test** on each — confirm green before saving

> You must update all three repos. Each authenticates independently against `packages.broadcom.com`.

---

### `tanzu-spring-dependencies-remote` returning 404

**Symptom:** Artifacts from `tanzu-spring-dependencies` path return 404 even though the repo appears connected.

**Root cause:** The repo URL was set to `https://packages.broadcom.com/artifactory/spring-enterprise/` (copied from Repository 1) instead of the correct `https://packages.broadcom.com/artifactory/tanzu-spring-dependencies/`.

**Fix:**
1. Open `tanzu-spring-dependencies-remote` in Artifactory
2. Verify the URL field — it must end in `/tanzu-spring-dependencies/`
3. Correct it, click **Test**, save

---

### App Advisor recipes not found (`spring commercial recipes cannot be downloaded`)

**Symptom:** Running `mvn tanzu-spring:advisor` fails with:
```
The Spring commercial recipes can not be downloaded.
Have you configured your Spring Enterprise Maven settings?
```

**Root cause:** `tanzu-maven-remote` is missing from `maven-virtual`.

**Fix:**
1. In Artifactory, open `maven-virtual` → **Edit**
2. Find `tanzu-maven-remote` in the **Available** column and move it to **Selected**
3. Ensure it is ordered above `maven-central-remote`
4. Save

---

### Recipes still fail after adding `tanzu-maven-remote` (Maven local cache)

**Symptom:** Even after fixing Artifactory, the advisor still fails with "artifact was not found during a previous attempt."

**Root cause:** Maven cached the previous 404 response locally and will not retry until the negative cache entry expires (default: 24 hours).

**Fix (developer runs this):**
```bash
rm -rf ~/.m2/repository/com/vmware/tanzu/spring/
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

---

### `tanzu-maven-remote` shows only `recipes/` — plugin not found

**Symptom:** Browsing `tanzu-maven-remote` in Artifactory shows only `com/vmware/tanzu/spring/recipes/` cached. The `tanzu-spring-maven-plugin` returns 404.

**Root cause:** The plugin has never been requested through Artifactory yet — Artifactory proxies on demand, so artifacts only appear in the cache after the first request.

**Fix:** Have a developer run:
```bash
mvn help:describe -Dplugin=com.vmware.tanzu.spring:tanzu-spring-maven-plugin:1.0.2
```

After this, Artifactory caches the plugin JARs and subsequent requests return 200.

---

### Wrong resolution order — open-source version served instead of commercial patch

**Symptom:** A developer specifies a commercial Spring Boot version in `pom.xml` but Maven resolves an older open-source version instead, or the build fails with "artifact not found."

**Root cause:** `maven-central-remote` is ordered **above** the Spring Enterprise remotes in `maven-virtual`. Artifactory finds a match in Maven Central first and returns it before checking the commercial repos.

**Fix:**
1. Open `maven-virtual` → **Edit**
2. In the Selected list, drag `spring-enterprise-remote`, `tanzu-spring-dependencies-remote`, and `tanzu-maven-remote` to positions **above** `maven-central-remote`
3. See [Section 6 — Repository order](#repository-order-in-maven-virtual--critical) for the recommended ordering
4. Save

---

### "Artifactory Smart Repository Detected" alert

**Symptom:** Artifactory shows a warning about Smart Remote Repository when saving one of the Spring Enterprise remotes.

**Action:** This is informational. Enabling statistics reporting for Smart Repository is optional and does not affect functionality. Dismiss the alert.

---

### Air-gapped / firewall blocking `packages.broadcom.com`

**Symptom:** All **Test** connections fail with timeout or connection refused.

**Fix:** Whitelist the following outbound HTTPS (port 443) from your Artifactory server:
- `packages.broadcom.com`

If your proxy requires specific IP allowlisting, check the Broadcom Support Portal for current IP ranges.

---

### Pull replication (proactive cache population)

If your Artifactory license supports **Pull Replication** (JFrog Pro or Enterprise), configure it to proactively pull TrueSource Spring Enterprise artifacts on a schedule rather than waiting for developer requests to populate the cache. This avoids the first-request slowness when developers run App Advisor for the first time.

Configure under: **Administration → Repositories → `spring-enterprise-remote` → Replication**

---

## 10. Reference

| Resource | Link |
|----------|------|
| Official Broadcom Admin Guide | [Artifact Repository Administrators Guide](https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/guide-artifact-repository-administrators.html#adding-remote-repository-in-artifactory) |
| Broadcom Support Portal (token generation) | [support.broadcom.com](https://support.broadcom.com) |
| Spring Enterprise release notes & Javadoc | [enterprise.spring.io](https://enterprise.spring.io) |
| Developer setup guide (this repo) | [setup-guide.md](setup-guide.md) |
| Developer demo script | [demo-steps.md](demo-steps.md) |
