#!/usr/bin/env bash
# Start the Java backend on macOS/Linux, loading backend/.env.
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "${JAVA_HOME:-}" ]]; then
  for candidate in "$PROJECT_ROOT/../.tools"/jdk-17*/Contents/Home "$PROJECT_ROOT/../.tools"/jdk-17*; do
    if [[ -x "$candidate/bin/java" ]]; then
      export JAVA_HOME="$candidate"
      export PATH="$JAVA_HOME/bin:$PATH"
      break
    fi
  done
fi

if ! command -v java >/dev/null 2>&1; then
  echo "Java 17 is required. Install a JDK and set JAVA_HOME."
  exit 1
fi

if [[ -f "$PROJECT_ROOT/backend/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$PROJECT_ROOT/backend/.env"
  set +a
else
  echo "backend/.env not found. Using defaults from application.yml."
fi

PORT="${PORT:-8081}"
echo "Starting backend on port $PORT..."
cd "$PROJECT_ROOT/backend"
exec ./mvnw spring-boot:run
