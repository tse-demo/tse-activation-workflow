#!/bin/bash
set -e

BOLD="\033[1m"
GREEN="\033[1;32m"
DIM="\033[2m"
RESET="\033[0m"

echo ""
echo -e "  ${BOLD}Resetting demo app to Spring Boot 2.7.3 baseline...${RESET}"
echo ""

echo -e "  ${DIM}→ Restoring pom.xml and source files from demo-start tag...${RESET}"
git checkout main 2>/dev/null || true

BRANCH="upgrade/spring-boot-4x"

# Delete remote branch if it exists
REMOTE_URL=$(git remote get-url origin 2>/dev/null || true)
if [ -n "$REMOTE_URL" ]; then
  REMOTE_EXISTS=$(git ls-remote --heads origin "$BRANCH" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$REMOTE_EXISTS" -gt 0 ]; then
    git push origin --delete "$BRANCH" 2>/dev/null \
      && echo -e "  ${DIM}→ Deleted remote branch origin/$BRANCH...${RESET}" \
      || echo -e "  ${DIM}→ Could not delete remote branch (may need token) — skipping...${RESET}"
  fi
fi

# Delete local branch if it exists
git branch -D "$BRANCH" 2>/dev/null && echo -e "  ${DIM}→ Deleted local branch $BRANCH...${RESET}" || true

git checkout demo-start -- pom.xml src/

LICENSE_DIRS=$(ls -d licenses*/ 2>/dev/null | wc -l | tr -d ' ')
if [ "$LICENSE_DIRS" -gt 0 ]; then
  echo -e "  ${DIM}→ Removing $LICENSE_DIRS advisor license temp director(ies)...${RESET}"
  rm -rf licenses*/
fi

if [ -d target/ ]; then
  echo -e "  ${DIM}→ Removing target/ build directory...${RESET}"
  rm -rf target/
fi

echo ""
echo -e "  ${GREEN}✅  Done. App is back to Spring Boot 2.7.3 (Java 11) — ready to demo.${RESET}"
echo ""
echo -e "  ${DIM}Next steps:${RESET}"
echo -e "  ${DIM}  mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'${RESET}"
echo -e "  ${DIM}  mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'${RESET}"
echo ""
