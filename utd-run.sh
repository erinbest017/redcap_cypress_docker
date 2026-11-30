#!/bin/bash
# UTD wrapper: regenerate the UTD Dockerfile, make sure the report packages are installed, then run the normal toolkit.
#   ./utd-run.sh                      normal run (fresh, disposable database)
#   UTD_PERSIST_DB=1 ./utd-run.sh     keep the database between restarts
cd "$(dirname "$0")"
if [ -d redcap_docker ]; then bash utd/utd-prepare.sh; fi

# Our cypress.config.js uses the mochawesome reporter, which upstream's package.json does not include.
# Install it once so headless runs (npx cypress run) work. run.sh's own "npm install" then keeps it.
if [ -d redcap_cypress ] && ! grep -q '"mochawesome"' redcap_cypress/package.json; then
  echo "Installing Mochawesome report packages..."
  (cd redcap_cypress && npm install --no-fund --no-audit --save-dev mochawesome mochawesome-merge mochawesome-report-generator)
fi

if [ "$UTD_PERSIST_DB" = "1" ]; then
  export COMPOSE_FILE=docker-compose.yml:docker-compose.override.yml:docker-compose.persist.yml
  echo "Database mode: PERSISTENT (mysql_data volume)"
else
  echo "Database mode: FRESH (tmpfs). Record this with your validation evidence."
fi
./run.sh "$@"
