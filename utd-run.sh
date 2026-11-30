#!/bin/bash
# UTD wrapper: install the UTD overlay, make sure the report packages are installed, then run the normal toolkit.
#   ./utd-run.sh                      normal run (fresh, disposable database)
#   UTD_PERSIST_DB=1 ./utd-run.sh     keep the database between restarts
cd "$(dirname "$0")"

# First run on a fresh clone: run.sh would clone redcap_docker and start the containers in one go,
# before our overlay exists. So we run only upstream's own first-time clone block first
# (extracted from run.sh, so it stays in sync with upstream). run.sh then skips it.
if [ ! -d redcap_cypress ]; then
  echo "First run: cloning the Vanderbilt repositories..."
  sed -n '/^if \[ ! -d "redcap_cypress" \]/,/^fi/p' run.sh | bash -e || { echo "Clone failed. Check your GitHub SSH access (ssh -T git@github.com)."; exit 1; }
fi

if [ -d redcap_docker ]; then bash utd/utd-prepare.sh; fi

# Headless runs use the mochawesome reporter, which upstream's package.json does not include.
# Install it once. run.sh's own "npm install" then keeps it.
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
