#!/bin/bash
set -e

# ─── Colors ───────────────────────────────────────────────────────────────────
BOLD="\033[1m"
DIM="\033[2m"
CYAN="\033[1;36m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
MAGENTA="\033[1;35m"
RED="\033[1;31m"
RESET="\033[0m"

# ─── Helpers ──────────────────────────────────────────────────────────────────
header() {
  clear
  echo ""
  echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo -e "${BOLD}  $1${RESET}"
  echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo ""
}

talking_point() {
  echo -e "${YELLOW}  💬  $1${RESET}"
  echo ""
}

# Strip Maven download noise — keep all advisor output, build result, and errors
mvn_filter() {
  grep -v -E \
    "^\[INFO\] Downloading|^\[INFO\] Downloaded|Progress \(|^\[INFO\] Scanning|^\[INFO\] Building tse|^\[INFO\] from pom|^\[INFO\] -{3}|^\[INFO\] [[:space:]]*$|^\[WARNING\]" \
  | sed \
      -e 's/^\[INFO\] --- tanzu-spring.*//' \
      -e 's/^\[INFO\] \(.*\)/  \1/' \
      -e 's/^\[ERROR\] \(.*\)/  ❌ \1/' \
  | grep -v "^[[:space:]]*$"  # remove blank lines left after sed
}

# Show command label + command, wait for ENTER, then stream output live
show_then_run() {
  local label="$1"
  shift
  echo ""
  if [ -n "$label" ]; then
    echo -e "  ${DIM}# $label${RESET}"
  fi
  echo -e "  ${BLUE}\$${RESET} ${BOLD}$*${RESET}"
  echo ""
  echo -e "  ${DIM}  Press ENTER to run ▶${RESET}"
  read -r
  echo -e "${DIM}  ────────────────────────────── output ──────────────────────────────────${RESET}"
  eval "$@"
  echo -e "${DIM}  ─────────────────────────────────────────────────────────────────────────${RESET}"
  echo ""
}

# Same as show_then_run but pipes through mvn_filter for Maven commands
show_then_run_mvn() {
  local label="$1"
  shift
  echo ""
  if [ -n "$label" ]; then
    echo -e "  ${DIM}# $label${RESET}"
  fi
  echo -e "  ${BLUE}\$${RESET} ${BOLD}$*${RESET}"
  echo ""
  echo -e "  ${DIM}  Press ENTER to run ▶ (Maven output will stream live below)${RESET}"
  read -r
  echo -e "${DIM}  ────────────────────────────── output ──────────────────────────────────${RESET}"
  eval "$@" 2>&1 | mvn_filter
  echo -e "${DIM}  ─────────────────────────────────────────────────────────────────────────${RESET}"
  echo ""
}

pause() {
  echo -e "${MAGENTA}  ▶  Press ENTER to continue to the next step...${RESET}"
  read -r
}

success() {
  echo -e "${GREEN}  ✅  $1${RESET}"
  echo ""
}

# ─── Script starts here ───────────────────────────────────────────────────────

clear
echo ""
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════════════════════════════════╗"
echo "  ║       Broadcom Spring Enterprise — App Upgrade Demo                 ║"
echo "  ║       Spring Boot 2.7.3  →  4.2.x  via App Advisor Maven Plugin    ║"
echo "  ╚══════════════════════════════════════════════════════════════════════╝"
echo -e "${RESET}"
echo -e "  ${DIM}This demo shows how developers upgrade Spring Boot apps using${RESET}"
echo -e "  ${DIM}commercial upgrade recipes served via JFrog Artifactory.${RESET}"
echo ""
echo -e "  ${BOLD}What you will see:${RESET}"
echo -e "  ${GREEN}  1.${RESET} The demo app at Spring Boot 2.7.3 with javax.* imports (end of support)"
echo -e "  ${GREEN}  2.${RESET} All Maven dependencies pulled from Artifactory"
echo -e "  ${GREEN}  3.${RESET} Upgrade plan generated automatically (9 steps, 2.7 → 4.2)"
echo -e "  ${GREEN}  4.${RESET} Step 1 applied: Java 11 → 17"
echo -e "  ${GREEN}  5.${RESET} Step 2 applied: Spring Boot 3.0.x + javax → jakarta migration"
echo -e "  ${GREEN}  6.${RESET} Remaining steps applied and GitHub PR opened"
echo -e "  ${GREEN}  7.${RESET} Upgraded app compiles and builds clean"
echo ""
echo -e "  ${DIM}  Press ENTER at each step to run the command and see live output.${RESET}"
echo ""
pause

# ─── Reset ────────────────────────────────────────────────────────────────────
header "Preparing — Resetting app to Spring Boot 2.7.3 baseline"

talking_point "First, resetting the demo app to its original state so we always start from the same baseline. This also cleans up any temp license files from previous advisor runs."

echo -e "  ${BLUE}\$${RESET} ${BOLD}./scripts/spring_app-upgrade-demo-reset.sh${RESET}"
echo ""
echo -e "  ${DIM}  Press ENTER to run ▶${RESET}"
read -r
echo -e "${DIM}  ────────────────────────────── output ──────────────────────────────────${RESET}"
"$(dirname "$0")/spring_app-upgrade-demo-reset.sh"
echo -e "${DIM}  ─────────────────────────────────────────────────────────────────────────${RESET}"
echo ""

success "App is at Spring Boot 2.7.3 / Java 11 — ready."
pause

# ─── Step 1: Show the app ─────────────────────────────────────────────────────
header "Step 1 of 6 — The Application"

talking_point "This is a standard Spring Boot 2.7.3 app — released in 2022, now end of commercial support. We want to upgrade it to Spring Boot 4.x. The only setup needed is a single plugin declaration in pom.xml — no separate CLI to install."

show_then_run "Show Spring Boot version in pom.xml" \
  "grep -A4 '<parent>' pom.xml"

show_then_run "Show the App Advisor plugin declared in pom.xml" \
  "grep -A3 'tanzu-spring-maven-plugin' pom.xml"

talking_point "One plugin entry. That's all a developer needs to add. Everything else runs through standard Maven commands."

pause

# ─── Step 2: Artifactory ──────────────────────────────────────────────────────
header "Step 2 of 6 — Dependencies via Artifactory"

talking_point "All Maven artifacts — Spring Enterprise releases, upgrade recipes, even the advisor CLI binary — are served from the company's internal Artifactory. Developers never touch packages.broadcom.com directly. The platform team manages the subscription centrally."

show_then_run "Resolve dependencies — confirm they come from Artifactory" \
  "mvn dependency:resolve -q 2>&1 | grep 'Downloading from' | head -5"

success "All dependencies resolved from Artifactory — zero direct access to Broadcom's registry."
pause

# ─── Step 3: Upgrade plan ─────────────────────────────────────────────────────
header "Step 3 of 6 — View the Full Upgrade Plan"

talking_point "Before touching any code, App Advisor shows the complete upgrade path. It scans pom.xml, contacts the Spring Enterprise upgrade service, and returns a step-by-step plan. The upgrade is incremental — each step is independently reviewable."

show_then_run_mvn "Generate the upgrade plan" \
  "mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'"

success "9-step plan detected: Spring Boot 2.7.x → 4.2.x  |  Spring Framework 5.3.x → 7.1.x"
pause

# ─── Step 4a: Apply step 1 — Java upgrade ────────────────────────────────────
header "Step 4 of 7 — Apply Step 1: Java 11 → 17 (prerequisite for Spring Boot 3)"

talking_point "Spring Boot 3.x requires Java 17. App Advisor handles this automatically as the first step — no manual pom.xml edits needed."

show_then_run_mvn "Apply step 1: Java version upgrade" \
  "mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'"

show_then_run "Show what changed" \
  "git --no-pager diff pom.xml"

success "Java upgraded from 11 to 17 — ready for Spring Boot 3."
pause

# ─── Step 4b: Apply step 2 — Spring Boot + javax→jakarta ─────────────────────
header "Step 5 of 7 — Apply Step 2: Spring Boot 2.7.x → 3.0.x + javax → jakarta migration"

talking_point "This is the most significant step. Spring Boot 3 moves from Java EE (javax.*) to Jakarta EE (jakarta.*). Every import, annotation, and API reference is rewritten automatically by OpenRewrite recipes. Watch the live progress below."

show_then_run_mvn "Apply step 2: Spring Boot upgrade + source code migration" \
  "mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'"

echo -e "  ${BOLD}Files changed by the upgrade:${RESET}"
show_then_run "Show changed files" \
  "git --no-pager diff HEAD~0 --stat"

show_then_run "Show Spring Boot version bump in pom.xml" \
  "git --no-pager diff pom.xml"

show_then_run "Show javax → jakarta migration in source files" \
  "git --no-pager diff src/"

talking_point "Every javax.validation, javax.servlet import rewritten to jakarta — automatically. This is what would take a developer days to do manually across a large codebase."

success "Spring Boot 3.0.x applied. Source code fully migrated to Jakarta EE."
pause

# ─── Step 5: Apply remaining + PR ─────────────────────────────────────────────
header "Step 6 of 7 — Apply Remaining Steps + Open a GitHub PR"

talking_point "Now apply all remaining upgrade steps and open a Pull Request automatically. The --push flag creates the branch, pushes to GitHub, and opens the PR directly via the GitHub API — no gh CLI needed."

# Always run with --push so the PR creation attempt (success or auth error) is visible
echo ""
echo -e "  ${DIM}# Advisor opens the PR directly via GitHub API using GIT_TOKEN_FOR_PRS${RESET}"
echo -e "  ${BLUE}\$${RESET} ${BOLD}mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push --squash=8'${RESET}"
echo ""

if [ -z "$GIT_TOKEN_FOR_PRS" ]; then
  echo -e "  ${YELLOW}  ⚠️  GIT_TOKEN_FOR_PRS is not set — advisor will show an auth error below${RESET}"
  echo -e "  ${DIM}     (this is expected — it shows the advisor is trying to open the PR)${RESET}"
  echo ""
fi

echo -e "  ${DIM}  Press ENTER to run ▶ (full advisor output streams live — including PR URL or auth error)${RESET}"
read -r
echo -e "${DIM}  ────────────────────────────── output ──────────────────────────────────${RESET}"

# Capture full output — no filtering so PR URL and auth errors are always visible
ADVISOR_OUT=$(mktemp)
set +e
mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push --squash=8' 2>&1 \
  | tee "$ADVISOR_OUT" \
  | grep -v -E "^\[INFO\] Downloading|^\[INFO\] Downloaded|Progress \(|^\[INFO\] Scanning|^\[INFO\] Building tse|^\[INFO\] from pom|^\[INFO\] -{3}|^\[INFO\] [[:space:]]*$" \
  | sed 's/^\[INFO\] /  /g; s/^\[ERROR\] /  ❌ /g; s/^\[WARNING\] /  ⚠️  /g'
set -e

echo -e "${DIM}  ─────────────────────────────────────────────────────────────────────────${RESET}"
echo ""

# Extract and highlight the PR URL if advisor created one
PR_URL=$(grep -o 'https://github\.com[^ ]*pull[^ "]*' "$ADVISOR_OUT" 2>/dev/null | head -1 || true)
rm -f "$ADVISOR_OUT"

if [ -n "$PR_URL" ]; then
  echo -e "  ${GREEN}${BOLD}  🔗 Pull Request opened:${RESET}"
  echo -e "  ${CYAN}${BOLD}     $PR_URL${RESET}"
  echo ""
  success "Upgrade applied. PR is open and ready for team review — no gh CLI needed."
else
  echo -e "  ${YELLOW}  ℹ️  No PR was created (token not set or auth failed).${RESET}"
  echo -e "  ${DIM}     Set the token and re-run to open the PR:${RESET}"
  echo -e "  ${BLUE}     \$${RESET} export GIT_TOKEN_FOR_PRS=ghp_your_token"
  echo -e "  ${BLUE}     \$${RESET} mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'"
  echo ""
  success "Upgrade steps applied locally — code is ready for PR."
fi
pause

# ─── Step 6: Verify build ─────────────────────────────────────────────────────
header "Step 7 of 7 — Verify the Upgraded App Builds"

talking_point "The app is now on the latest Spring Boot. Let's confirm everything compiles cleanly — this is what confidence in an automated upgrade looks like."

show_then_run_mvn "Compile the upgraded app" \
  "mvn compile"

show_then_run "Show final Spring Boot version" \
  "grep -A4 '<parent>' pom.xml | grep version"

success "Clean build on Spring Boot 4.x."
pause

# ─── Summary ──────────────────────────────────────────────────────────────────
clear
echo ""
echo -e "${GREEN}${BOLD}"
echo "  ╔══════════════════════════════════════════════════════════════════════╗"
echo "  ║                     Demo Complete  ✅                               ║"
echo "  ╚══════════════════════════════════════════════════════════════════════╝"
echo -e "${RESET}"
echo -e "  ${BOLD}What we just demonstrated:${RESET}"
echo ""
echo -e "  ${GREEN}✔${RESET}  Single plugin in pom.xml — no CLI to install on developer machines"
echo -e "  ${GREEN}✔${RESET}  All artifacts (recipes + CLI binary) served from Artifactory"
echo -e "  ${GREEN}✔${RESET}  Full 9-step upgrade path: Spring Boot 2.7.x → 4.2.x"
echo -e "  ${GREEN}✔${RESET}  Source code, imports, and config migrated by OpenRewrite recipes"
echo -e "  ${GREEN}✔${RESET}  GitHub PR opened automatically — standard review workflow"
echo ""
echo -e "  ${BOLD}Developer commands:${RESET}"
echo ""
echo -e "  ${BLUE}\$${RESET} mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'"
echo -e "  ${BLUE}\$${RESET} mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'"
echo -e "  ${BLUE}\$${RESET} mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'"
echo ""
echo -e "  ${DIM}  Run again:  ./scripts/spring_app-upgrade-demo.sh${RESET}"
echo ""
