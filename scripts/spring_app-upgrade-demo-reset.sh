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
git branch -D upgrade/spring-boot-4x 2>/dev/null && echo -e "  ${DIM}→ Removed upgrade/spring-boot-4x branch...${RESET}" || true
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
