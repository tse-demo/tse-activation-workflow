# Developer Guide: Spring App Upgrade with App Advisor

This guide is for **developers** who want to upgrade a Spring Boot application using Broadcom App Advisor. It assumes your platform/admin team has already configured JFrog Artifactory with the Spring Enterprise repository mirror.

Two approaches are covered — choose one or both:

| Approach | Best for |
|----------|----------|
| **Maven Plugin** | CI-friendly, no separate CLI install, upgrade runs as part of `mvn` |
| **CLI** | Interactive use, scripting, works without modifying `pom.xml` |

---

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Configure Maven to Use Artifactory](#2-configure-maven-to-use-artifactory)
3. [Add the Maven Plugin to Your Project](#3-add-the-maven-plugin-to-your-project)
4. [View the Upgrade Plan](#4-view-the-upgrade-plan)
5. [Apply the Upgrade](#5-apply-the-upgrade)
6. [Create an Upgrade Pull Request](#6-create-an-upgrade-pull-request)
7. [CLI Alternative](#7-cli-alternative)
8. [Troubleshooting](#8-troubleshooting)

---

## 1. Prerequisites

| Tool | Minimum Version | How to verify |
|------|----------------|--------------|
| Java | 17 | `java -version` |
| Maven | 3.6.3–3.10.3 | `mvn --version` |
| Git | 2.x | `git --version` |

You will also need:
- The URL of your internal Artifactory Maven virtual repository (ask your platform team)
- Your Artifactory username and password/API key

---

## 2. Configure Maven to Use Artifactory

Create or update `~/.m2/settings.xml` to route all Maven requests through your company's Artifactory instance. This ensures your builds use the Spring Enterprise artifacts your company has licensed.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0
                              https://maven.apache.org/xsd/settings-1.0.0.xsd">

  <servers>
    <server>
      <id>company-artifactory</id>
      <username>YOUR_USERNAME</username>
      <password>YOUR_PASSWORD_OR_API_KEY</password>
    </server>
  </servers>

  <mirrors>
    <mirror>
      <id>company-artifactory</id>
      <mirrorOf>*</mirrorOf>
      <name>Company Artifactory Maven Virtual</name>
      <url>https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/</url>
    </mirror>
  </mirrors>

  <profiles>
    <profile>
      <id>artifactory</id>
      <repositories>
        <repository>
          <id>company-artifactory</id>
          <url>https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/</url>
          <releases><enabled>true</enabled></releases>
          <snapshots><enabled>false</enabled></snapshots>
        </repository>
      </repositories>
      <pluginRepositories>
        <pluginRepository>
          <id>company-artifactory</id>
          <url>https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/</url>
          <releases><enabled>true</enabled></releases>
          <snapshots><enabled>false</enabled></snapshots>
        </pluginRepository>
      </pluginRepositories>
    </profile>
  </profiles>

  <activeProfiles>
    <activeProfile>artifactory</activeProfile>
  </activeProfiles>

</settings>
```

Replace:
- `YOUR_ARTIFACTORY_HOST` — e.g., `artifactory.yourcompany.com`
- `YOUR_USERNAME` / `YOUR_PASSWORD_OR_API_KEY` — your Artifactory credentials

> **Note:** The `pluginRepositories` section is required for Maven to discover the `tanzu-spring-maven-plugin`. If you prefer not to edit `settings.xml`, you can declare a `pluginRepositories` block directly in your `pom.xml` (see Section 3).

**Verify the configuration:**

```bash
mvn dependency:get -Dartifact=org.springframework.boot:spring-boot-starter:3.3.0
# Output should show "Downloading from company-artifactory: https://..."
```

---

## 3. Add the Maven Plugin to Your Project

Add the `tanzu-spring-maven-plugin` to your `pom.xml`. This lets you run App Advisor commands directly via `mvn` without installing any separate CLI.

### Add the plugin to `<build>`

```xml
<build>
  <plugins>
    <!-- your existing plugins, e.g. spring-boot-maven-plugin -->

    <plugin>
      <groupId>com.vmware.tanzu.spring</groupId>
      <artifactId>tanzu-spring-maven-plugin</artifactId>
      <version>1.0.2</version>
    </plugin>
  </plugins>
</build>
```

### Add a `<pluginRepositories>` block (only needed if not configured in `settings.xml`)

```xml
<pluginRepositories>
  <pluginRepository>
    <id>company-artifactory</id>
    <name>Artifactory Maven Virtual</name>
    <url>https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/</url>
    <releases><enabled>true</enabled></releases>
    <snapshots><enabled>false</enabled></snapshots>
  </pluginRepository>
</pluginRepositories>
```

### Complete `pom.xml` sample (Spring Boot 2.7.3 starting point)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>

  <parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>2.7.3</version>
    <relativePath/>
  </parent>

  <groupId>com.example</groupId>
  <artifactId>my-spring-app</artifactId>
  <version>0.0.1-SNAPSHOT</version>

  <properties>
    <java.version>11</java.version>
  </properties>

  <dependencies>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-test</artifactId>
      <scope>test</scope>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-maven-plugin</artifactId>
      </plugin>
      <plugin>
        <groupId>com.vmware.tanzu.spring</groupId>
        <artifactId>tanzu-spring-maven-plugin</artifactId>
        <version>1.0.2</version>
      </plugin>
    </plugins>
  </build>

  <!-- Only needed if pluginRepositories is not in settings.xml -->
  <pluginRepositories>
    <pluginRepository>
      <id>company-artifactory</id>
      <url>https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/</url>
      <releases><enabled>true</enabled></releases>
      <snapshots><enabled>false</enabled></snapshots>
    </pluginRepository>
  </pluginRepositories>

</project>
```

**Verify the plugin resolves:**

```bash
mvn help:describe -Dplugin=com.vmware.tanzu.spring:tanzu-spring-maven-plugin:1.0.2
# Should print: "Goal Prefix: tanzu-spring" with 4 goals listed
```

---

## 4. View the Upgrade Plan

Before making any changes, preview the full upgrade path for your project.

### Maven Plugin

```bash
mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'
```

### CLI

```bash
advisor upgrade-plan get -b mvn
```

**Expected output for a Spring Boot 2.7.3 app:**

```
[INFO] Projects discovered:
[INFO]   - spring-boot: 2.7.x → 4.2.x
[INFO]   - spring-framework: 5.3.x → 7.1.x
[INFO]
[INFO] Upgrade Plan:
[INFO]   - Step 1:
[INFO]       * Upgrade spring-boot from 2.7.x to 3.0.x
[INFO]       * Upgrade spring-framework from 5.3.x to 6.0.x
[INFO]   - Step 2:
[INFO]       * Upgrade spring-boot from 3.0.x to 3.1.x
[INFO]   - Step 3:
[INFO]       * Upgrade spring-boot from 3.1.x to 3.2.x
[INFO]   ...
[INFO]   - Step 9:
[INFO]       * Upgrade spring-boot from 4.1.x to 4.2.x
[INFO]       * Upgrade spring-framework from 7.0.x to 7.1.x
```

App Advisor applies upgrades **incrementally**. Each step produces a safe, reviewable diff.

---

## 5. Apply the Upgrade

### Step-by-step (recommended for production apps)

Apply one step at a time, test, then proceed.

**Maven Plugin:**

```bash
# Apply step 1 (e.g., Spring Boot 2.7.x → 3.0.x)
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'

# Review what changed
git diff

# Run tests
mvn test

# If tests pass, commit and move to next step
git add .
git commit -m "chore: upgrade spring-boot 2.7.x to 3.0.x (App Advisor step 1)"

# Apply step 2
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

**CLI:**

```bash
advisor upgrade-plan apply -b mvn
git diff
mvn test
git add . && git commit -m "chore: upgrade spring-boot 2.7.x to 3.0.x"
advisor upgrade-plan apply -b mvn
```

### What the upgrade changes (Spring Boot 2.7 → 3.0 example)

| File | Change |
|------|--------|
| `pom.xml` | Spring Boot version bumped, Java 11 → 17 |
| `*.java` | `javax.*` imports replaced with `jakarta.*` |
| `BookController.java` | Trailing slash URL variants added (Spring 6 routing change) |
| `application.properties` | Deprecated property names updated, logging date format added |

### Apply multiple steps (squash)

**Maven Plugin:**

```bash
# Apply first 3 steps as a single commit
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --squash=3'
```

**CLI:**

```bash
advisor upgrade-plan apply -b mvn --squash=3
```

---

## 6. Create an Upgrade Pull Request

### Automatic PR (recommended)

The `--push` flag applies the upgrade, creates a branch, and opens a GitHub PR automatically.

**Maven Plugin:**

```bash
# GitHub PAT with 'repo' scope (create at: github.com/settings/tokens)
export GIT_TOKEN_FOR_PRS=ghp_your_token_here

mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'
```

**CLI:**

```bash
export GIT_TOKEN_FOR_PRS=ghp_your_token_here
advisor upgrade-plan apply -b mvn --push
```

Apply multiple steps and open a single PR:

```bash
# Maven Plugin
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push --squash=3'

# CLI
advisor upgrade-plan apply -b mvn --push --squash=3
```

### Manual PR via GitHub CLI

```bash
# After applying upgrade steps locally
git checkout -b upgrade/spring-boot-3

git add .
git commit -m "chore: upgrade Spring Boot 2.7.3 to 3.0.x via App Advisor"
git push origin upgrade/spring-boot-3

gh pr create \
  --title "Upgrade Spring Boot 2.7.3 → 3.0.x (App Advisor)" \
  --body "## Summary
Automated upgrade applied via Broadcom App Advisor.

## Changes
- Java 11 → 17
- Spring Boot 2.7.3 → 3.0.x
- Spring Framework 5.3.x → 6.0.x
- javax.* → jakarta.* migrations applied

## Verification
- [ ] \`mvn test\` passes on this branch
- [ ] Application starts successfully
- [ ] API endpoints respond correctly" \
  --base main
```

---

## 7. CLI Alternative

If you prefer not to modify `pom.xml`, install the App Advisor CLI directly.

### Install (macOS arm64)

```bash
# Download from your Broadcom support portal or packages.broadcom.com
curl -LO https://packages.broadcom.com/artifactory/tanzu-maven/com/vmware/tanzu/spring/app-advisor/1.7.4/app-advisor-1.7.4-osx-aarch64.zip
unzip app-advisor-*.zip
chmod +x advisor
sudo mv advisor /usr/local/bin/advisor
advisor --version
```

### Install (Linux amd64)

```bash
curl -LO https://packages.broadcom.com/artifactory/tanzu-maven/com/vmware/tanzu/spring/app-advisor/1.7.4/app-advisor-1.7.4-linux-amd64.zip
unzip app-advisor-*.zip
chmod +x advisor
sudo mv advisor /usr/local/bin/advisor
```

### CLI usage (equivalent commands)

| Task | Maven Plugin | CLI |
|------|-------------|-----|
| View upgrade plan | `mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'` | `advisor upgrade-plan get -b mvn` |
| Apply next step | `mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'` | `advisor upgrade-plan apply -b mvn` |
| Apply + open PR | `mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'` | `advisor upgrade-plan apply -b mvn --push` |
| Squash N steps | `mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --squash=N'` | `advisor upgrade-plan apply -b mvn --squash=N` |

---

## 8. Troubleshooting

### "Spring commercial recipes cannot be downloaded"

**Full error:**
```
The Spring commercial recipes can not be downloaded. Have you configured
your Spring Enterprise Maven settings?
```

**Cause:** Your Artifactory virtual repository is missing the `tanzu-maven` remote repo. This repo hosts the upgrade recipe JARs (`com.vmware.tanzu.spring.recipes`).

**Fix (ask your Artifactory admin):**
> Admin must add a remote repository pointing to `https://packages.broadcom.com/artifactory/tanzu-maven/` with valid Spring Enterprise credentials, and include it in the Maven virtual repository.

**Developer workaround after admin fix:**
```bash
rm -rf ~/.m2/repository/com/vmware/tanzu/spring/recipes/
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

---

### "artifact was not found during a previous attempt — failure was cached"

**Cause:** Maven caches failed resolution attempts. Even after Artifactory is fixed, Maven won't retry until you clear the cache.

```bash
rm -rf ~/.m2/repository/com/vmware/tanzu/spring/
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

---

### Plugin not found: `tanzu-spring-maven-plugin`

**Cause:** Maven can't find the plugin because there's no `pluginRepository` pointing to Artifactory.

**Fix Option A** — add to `pom.xml`:
```xml
<pluginRepositories>
  <pluginRepository>
    <id>company-artifactory</id>
    <url>https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/</url>
    <releases><enabled>true</enabled></releases>
    <snapshots><enabled>false</enabled></snapshots>
  </pluginRepository>
</pluginRepositories>
```

**Fix Option B** — add to `~/.m2/settings.xml` inside the active profile:
```xml
<pluginRepositories>
  <pluginRepository>
    <id>company-artifactory</id>
    <url>https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/</url>
    <releases><enabled>true</enabled></releases>
    <snapshots><enabled>false</enabled></snapshots>
  </pluginRepository>
</pluginRepositories>
```

---

### `mvn test` fails after upgrade

Each upgrade step changes APIs. Common fixes after upgrading to Spring Boot 3.x:

| Issue | Fix |
|-------|-----|
| `javax.*` imports not found | Replace with `jakarta.*` (Spring Boot 3 uses Jakarta EE 9+) — usually done automatically |
| Test context fails to load | Check `@SpringBootTest` configuration and test slice usage |
| Security config compilation errors | Spring Security 6.x changed `HttpSecurity` configuration |
| `management.endpoint.*` properties not recognized | Property names changed in Spring Boot 3 — check the migration guide |

Run `mvn test` after each step to catch issues early.

---

### `--push` flag fails: "GIT_TOKEN_FOR_PRS not set"

```bash
export GIT_TOKEN_FOR_PRS=ghp_your_github_pat
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'
```

The token must have `repo` scope. Create one at:
`github.com` → Settings → Developer Settings → Personal Access Tokens → **Generate new token (classic)** → check `repo`

---

### Upgrade hangs on "Validating license" for >5 minutes

**Cause:** First run downloads recipe JARs from Artifactory (may be slow on first cache population).

**Expected:**
- First run: 3–5 minutes (Artifactory fetches from packages.broadcom.com and caches)
- Subsequent runs: under 30 seconds (served from Artifactory cache)

If it hangs more than 10 minutes, verify Artifactory is reachable:
```bash
curl -s -o /dev/null -w "%{http_code}" \
  "https://YOUR_ARTIFACTORY_HOST/artifactory/maven-virtual/com/vmware/tanzu/spring/recipes/rewrite-spring/1.5.5/rewrite-spring-1.5.5.pom"
# Should return 200
```
