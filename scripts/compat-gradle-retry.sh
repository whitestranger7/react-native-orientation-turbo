#!/usr/bin/env bash
# React Native resolves Foojay in its included Gradle build, before any app tasks.
# Retry only that plugin lookup. Keep each attempt in the caller's build log.
set -euo pipefail

log=$(mktemp)
trap 'rm -f "$log"' EXIT

for delay in 10 30 0; do
  if "$@" 2>&1 | tee "$log"; then
    exit 0
  else
    status=$?
  fi

  if (( delay == 0 )) || ! grep -Fq "could not resolve plugin artifact 'org.gradle.toolchains.foojay-resolver-convention:" "$log"; then
    exit "$status"
  fi

  echo "Gradle could not resolve the Foojay plugin. Retrying in ${delay}s..." >&2
  sleep "$delay"
done
