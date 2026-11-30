#!/bin/bash
# Installs the UTD overlay into the (separately cloned) redcap_docker folder.
# Run automatically by ../utd-run.sh and ../utd-update.sh. Safe to run any time.
set -e
UTD="$(cd "$(dirname "$0")" && pwd)"
DOCKER="$UTD/../redcap_docker"
if [ ! -d "$DOCKER/app" ]; then
  echo "redcap_docker not found yet (it is cloned by run.sh on first start). Skipping overlay for now."
  exit 0
fi
cp "$UTD/docker-compose.override.yml" "$UTD/docker-compose.persist.yml" "$DOCKER/"
# Dockerfile.utd = upstream Dockerfile (minus its CMD) + UTD additions
grep -v '^CMD ' "$DOCKER/app/Dockerfile" > "$DOCKER/app/Dockerfile.utd"
cat "$UTD/utd-additions.Dockerfile" >> "$DOCKER/app/Dockerfile.utd"
mkdir -p "$HOME/Documents/secure_redcap_files"
echo "UTD overlay installed into redcap_docker"
