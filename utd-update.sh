#!/bin/bash
# UTD wrapper: update the toolkit, then regenerate the UTD Dockerfile and rebuild with the overlay.
cd "$(dirname "$0")"
if [ "$UTD_PERSIST_DB" = "1" ]; then
  export COMPOSE_FILE=docker-compose.yml:docker-compose.override.yml:docker-compose.persist.yml
fi

# Our Mochawesome install edits package.json / package-lock.json, which would block upstream's git pull.
# Discard those two files' local changes first; utd-run.sh reinstalls Mochawesome afterwards.
if [ -d redcap_cypress/.git ]; then
  git -C redcap_cypress checkout -- package.json package-lock.json 2>/dev/null || true
fi

bash ./update.sh "$@" || exit $?
bash utd/utd-prepare.sh
(cd redcap_docker && docker compose up -d --build --remove-orphans)
echo "Update finished. Now run ./utd-run.sh (it reinstalls the Mochawesome packages)."
