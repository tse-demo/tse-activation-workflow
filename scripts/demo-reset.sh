#!/bin/bash
set -e

echo "Resetting demo app to Spring Boot 2.7.3 baseline..."

git checkout demo-start -- pom.xml src/main/java src/main/resources/application.properties

rm -rf licenses*/ target/ src/main/resources/META-INF/

echo "Done. App is back to Spring Boot 2.7.3 (Java 11) — ready to demo."
echo ""
echo "Next steps:"
echo "  mvn tanzu-spring:advisor -Dcommand='upgrade-plan get'"
echo "  mvn tanzu-spring:advisor -Dcommand='upgrade-plan apply'"
