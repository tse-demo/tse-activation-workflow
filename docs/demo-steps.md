# Live Demo Script: Spring Enterprise + App Advisor Upgrade Workflow

Step-by-step walkthrough for delivering a live demo of the full Broadcom Spring Enterprise upgrade workflow using JFrog Artifactory, the App Advisor Maven plugin, and GitHub PR creation.

**Demo duration:** ~15 minutes  
**Audience:** Developers, platform engineers, architects

---

## Demo Architecture

```
Developer Laptop
    │
    ▼  mvn tanzu-spring:advisor (Maven plugin)
JFrog Artifactory  ──────────────▶  packages.broadcom.com
  maven-virtual                     ├── spring-enterprise/
    ├── spring-enterprise-remote     ├── tanzu-spring-dependencies/
    ├── tanzu-spring-deps-remote     └── tanzu-maven/  (plugin + upgrade recipes)
    ├── tanzu-maven-remote
    └── maven-central-remote
    │
    ▼  (upgrade applied locally)
GitHub Repository
    └── Pull Request opened by App Advisor
```

---

## Pre-Demo Checklist

Run through these before the demo to avoid issues during the live session:

- [ ] Artifactory is running and accessible:
  ```bash
  curl -s -o /dev/null -w "%{http_code}" http://YOUR_ARTIFACTORY/artifactory/api/system/ping
  # → 200
  ```
- [ ] `~/.m2/settings.xml` mirror points to Artifactory
- [ ] Demo app is on `main` branch with Spring Boot 2.7.3: `grep 'version' pom.xml | head -5`
- [ ] Plugin resolves: `mvn help:describe -Dplugin=com.vmware.tanzu.spring:tanzu-spring-maven-plugin:1.0.2`
- [ ] App builds clean: `mvn compile -q`
- [ ] `GIT_TOKEN_FOR_PRS` env var is set with a valid GitHub PAT (`repo` scope)
- [ ] Git remote is set: `git remote -v` shows `github.com/YOUR_ORG/YOUR_REPO`

---

## Demo Steps

### Step 1 — Show the Demo App (1 min)

Open `pom.xml` and highlight the outdated Spring Boot version:

```bash
grep -A3 '<parent>' pom.xml
```

**Expected output:**
```xml
<parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>2.7.3</version>
```

**Talking point:**
> "This is a standard Spring Boot app on version 2.7.3 — released in 2022 and now end of commercial support. We want to upgrade it to Spring Boot 3.x, which requires Java 17 and migrates from javax to jakarta APIs. Doing this manually is risky and time-consuming. App Advisor automates the entire process."

Also show the plugin already declared in `pom.xml`:

```bash
grep -A3 'tanzu-spring-maven-plugin' pom.xml
```

**Talking point:**
> "The only setup required is adding the `tanzu-spring-maven-plugin` to pom.xml — a single plugin declaration. Everything else is driven by Maven. No separate CLI to install or manage."

---

### Step 2 — Show Maven Pulling from Artifactory (1 min)

```bash
mvn dependency:resolve -q 2>&1 | grep "Downloading from" | head -5
```

**Expected output:**
```
Downloading from company-artifactory: http://YOUR_ARTIFACTORY/artifactory/maven-virtual/...
```

**Talking point:**
> "All Maven dependencies — including Spring Enterprise commercial releases — are served through our internal Artifactory instance. Developers never need to configure packages.broadcom.com directly. The platform team manages the Spring Enterprise subscription centrally, and developers just point their settings.xml at Artifactory."

---

### Step 3 — View the Full Upgrade Plan (2 min)

```bash
mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'
```

**Expected output:**
```
[INFO] --- tanzu-spring:1.0.2:advisor @ tse-activation-workflow ---
[INFO]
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
[INFO]   ...
[INFO]   - Step 9:
[INFO]       * Upgrade spring-boot from 4.1.x to 4.2.x
```

**Talking point:**
> "App Advisor gives us a complete, incremental upgrade path — 9 safe steps from Spring Boot 2.7 all the way to 4.2. It doesn't just bump the version number. Each step applies OpenRewrite recipes that transform source code, update import statements, migrate deprecated APIs, and adjust configuration files automatically. Notice the upgrade plan is fetched via Maven — the plugin downloads the advisor CLI automatically from Artifactory."

---

### Step 4 — Apply the First Upgrade Step (3 min)

```bash
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

Wait for the output:
```
[INFO] 🏃 [ 1 / 3 ] Validating the license of rewrite artifacts  ok
[INFO] 🏃 [ 2 / 3 ] Fetching and processing upgrade plan details  ok
[INFO]
[INFO] Projects to upgrade:
[INFO]   * spring-boot from 2.7.x to 3.0.x
[INFO]   * spring-framework from 5.3.x to 6.0.x
[INFO]
[INFO] 🔨 [ 3 / 3 ] Upgrading sources...  ok
[INFO]
[INFO] 👍 Successfully applied upgrade.
[INFO] BUILD SUCCESS
```

Show the diff:

```bash
git diff
```

**Expected diff highlights:**
```diff
-        <version>2.7.3</version>   <!-- Spring Boot parent -->
+        <version>3.0.20</version>

-        <java.version>11</java.version>
+        <java.version>17</java.version>
```

```diff
-@RequestMapping("/api/books")
+@RequestMapping({"/api/books", "/api/books/"})
```

**Talking point:**
> "Step 1 upgraded Spring Boot from 2.7.3 to 3.0.x and Java from 11 to 17 — prerequisites for the full upgrade path. Notice the plugin also updated the controller to handle Spring 6's changed routing behavior around trailing slashes. This is the kind of subtle, non-obvious change that breaks apps when done manually. App Advisor handles it automatically."

---

### Step 5 — Apply All Remaining Steps and Open a PR (5 min)

```bash
export GIT_TOKEN_FOR_PRS=ghp_your_token_here

mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push --squash=8'
```

This command:
1. Applies steps 2 through 9 (Spring Boot 3.0 → 3.1 → ... → 4.2)
2. Creates a new Git branch
3. Pushes to GitHub
4. Opens a Pull Request

**Talking point while it runs:**
> "The `--push` flag does everything — applies the remaining upgrade steps, creates a branch, pushes the code, and opens a PR on GitHub. The upgrade recipes are commercial artifacts from Spring Enterprise — they know the exact API changes, deprecations, and configuration renames across every minor version."

After completion, open the GitHub PR in a browser:

```bash
gh pr list
```

**Show the PR diff** — highlight:
- `pom.xml`: Spring Boot version chain (3.0 → 3.1 → ... → 4.2)
- Java source files: `javax` → `jakarta` migrations
- `application.properties`: renamed or restructured properties

**Talking point:**
> "The PR is ready for review. The developer didn't write a single line of migration code. The team reviews the diff, runs CI, and merges. This is what a fully automated upgrade workflow looks like — from a 2022 end-of-support version to the latest Spring Boot in one standard `mvn` command."

---

### Step 6 — Verify the Upgraded App Builds (2 min)

```bash
mvn compile -q && echo "Build successful"
```

```bash
mvn test
```

**Talking point:**
> "The app compiles and tests pass on Spring Boot 3.x. This is what confidence in an upgrade looks like — automated, tested, and merged via a standard PR workflow."

---

## Key Talking Points Summary

| What you show | What it proves |
|---------------|----------------|
| Plugin in `pom.xml` | Zero additional tooling — just a Maven dependency |
| Maven pulling from Artifactory | Spring Enterprise subscription is centrally managed |
| `mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'` | Upgrade path is predictable and transparent |
| `mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'` | Migration is automated — saves days of manual work |
| PR created automatically with `--push` | Upgrade fits into existing developer workflow |
| All recipes via Artifactory | Full audit trail — platform team controls available versions |

---

## Common Demo Interruptions and Recovery

### "Validating license" step takes too long

This happens on the first run when recipes are not yet cached in Artifactory. It takes 3–5 minutes while Artifactory fetches from packages.broadcom.com.

**Recovery:** While it runs, explain the architecture (Step 2 talking point). It will complete.

### Plugin or recipes not found (404)

```bash
# Clear local Maven cache and retry
rm -rf ~/.m2/repository/com/vmware/tanzu/spring/
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'
```

### Git push fails

```bash
# Verify token is set and has repo scope
echo $GIT_TOKEN_FOR_PRS
# If empty, re-export it
export GIT_TOKEN_FOR_PRS=ghp_your_token
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'
```

### App is already partially upgraded (not on 2.7.3)

```bash
# Reset the demo app to the original state
git checkout main
git reset --hard origin/main
```

---

## After the Demo

Clean up branches created during the demo:

```bash
# Close the PR and delete the branch
gh pr close <pr-number> --delete-branch

# Reset pom.xml back to 2.7.3 for the next demo run
git checkout main
git reset --hard <original-commit-sha>
git push --force origin main
```
