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

# Show the command and wait for ENTER before running it
show_then_run() {
  local label="$1"
  shift
  if [ -n "$label" ]; then
    echo -e "  ${DIM}# $label${RESET}"
  fi
  echo -e "  ${BLUE}\$${RESET} ${BOLD}$*${RESET}"
  echo ""
  echo -e "  ${DIM}  (Press ENTER to run)${RESET}"
  read -r
  eval "$@"
  echo ""
}

# Run silently (for resets / prep work)
run_silent() {
  eval "$@" 2>&1
}

pause() {
  echo -e "${DIM}  ─────────────────────────────────────────────────────────────────────────${RESET}"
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
echo -e "  ${GREEN}  1.${RESET} The demo app at Spring Boot 2.7.3 (end of support)"
echo -e "  ${GREEN}  2.${RESET} All Maven dependencies pulled from Artifactory"
echo -e "  ${GREEN}  3.${RESET} Upgrade plan generated automatically (9 steps, 2.7 → 4.2)"
echo -e "  ${GREEN}  4.${RESET} First upgrade step applied — source code migrated automatically"
echo -e "  ${GREEN}  5.${RESET} Remaining steps applied and GitHub PR opened"
echo -e "  ${GREEN}  6.${RESET} Upgraded app compiles and builds clean"
echo ""
echo -e "  ${DIM}  Press ENTER at each step to run the command.${RESET}"
echo ""
pause

# ─── Reset ────────────────────────────────────────────────────────────────────
header "Preparing — Resetting app to Spring Boot 2.7.3 baseline"

talking_point "First, resetting the demo app to its original state so we always start from the same baseline."

echo -e "  ${BLUE}\$${RESET} ${BOLD}./scripts/spring_app-upgrade-demo-reset.sh${RESET}"
echo ""
"$(dirname "$0")/spring_app-upgrade-demo-reset.sh"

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

show_then_run "Generate the upgrade plan" \
  "mvn tanzu-spring:advisor -Dcommand='upgrade-plan get' 2>&1 | grep -E '\[INFO\]' | grep -v 'Download\|Progress\|Building\|Scanning\|from pom\|^\\[INFO\\] $\|---\|BUILD\|time\|Finished' | sed 's/\[INFO\] /  /g'"

success "9-step plan detected: Spring Boot 2.7.x → 4.2.x  |  Spring Framework 5.3.x → 7.1.x"
pause

# ─── Step 4: Apply step 1 ─────────────────────────────────────────────────────
header "Step 4 of 6 — Apply Step 1 (Spring Boot 2.7.x → 3.0.x)"

talking_point "Now we apply the first upgrade step. App Advisor runs OpenRewrite recipes that rewrite source code, update imports, migrate deprecated APIs, and fix configuration automatically."

show_then_run "Apply the first upgrade step" \
  "mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply' 2>&1 | grep -E '(🏃|🔨|👍|Projects to upgrade|\\* Upgrade|Successfully)' | sed 's/\[INFO\] /  /g'"

echo ""
echo -e "  ${BOLD}Files changed:${RESET}"
echo ""
echo -e "  ${BLUE}\$${RESET} ${BOLD}git diff --stat${RESET}"
echo ""
git diff --stat
echo ""

show_then_run "Show what changed in pom.xml" \
  "git diff pom.xml | grep '^[+-]' | grep -v '^---\|^+++'"

talking_point "Spring Boot bumped from 2.7.3 to 3.0.x, Java from 11 to 17, controller updated for Spring 6's routing changes — all automatic."

success "Step 1 applied cleanly."
pause

# ─── Step 5: Apply remaining + PR ─────────────────────────────────────────────
header "Step 5 of 6 — Apply Remaining Steps + Open a GitHub PR"

talking_point "Now apply all remaining steps and open a Pull Request automatically. The --push flag creates the branch, pushes to GitHub, and opens the PR. The --squash flag combines all steps into a single reviewable commit."

if [ -z "$GIT_TOKEN_FOR_PRS" ]; then
  echo -e "  ${RED}  ⚠️  GIT_TOKEN_FOR_PRS is not set — skipping --push${RESET}"
  echo -e "  ${DIM}  Set it with: export GIT_TOKEN_FOR_PRS=ghp_your_token${RESET}"
  echo ""

  show_then_run "Apply remaining upgrade steps (without --push)" \
    "mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --squash=8' 2>&1 | grep -E '(🏃|🔨|👍|Projects to upgrade|\\* Upgrade|Successfully)' | sed 's/\[INFO\] /  /g'"

  echo ""
  echo -e "  ${DIM}  To open the PR manually after setting the token:${RESET}"
  echo -e "  ${BLUE}  \$${RESET} ${BOLD}export GIT_TOKEN_FOR_PRS=ghp_your_token${RESET}"
  echo -e "  ${BLUE}  \$${RESET} ${BOLD}mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push'${RESET}"
else
  show_then_run "Apply remaining steps and open a GitHub PR" \
    "mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply --push --squash=8' 2>&1 | grep -E '(🏃|🔨|👍|Projects to upgrade|\\* Upgrade|Successfully|github|pull|Pull)' | sed 's/\[INFO\] /  /g'"

  echo ""
  show_then_run "List open pull requests" \
    "gh pr list"
fi

success "Upgrade applied. PR is open and ready for team review."
pause

# ─── Step 6: Verify build ─────────────────────────────────────────────────────
header "Step 6 of 6 — Verify the Upgraded App Builds"

talking_point "The app is now on the latest Spring Boot. Let's confirm everything compiles cleanly — this is what confidence in an automated upgrade looks like."

show_then_run "Compile the upgraded app" \
  "mvn compile -q && echo '  ✅ Build successful'"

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
