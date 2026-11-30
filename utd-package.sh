#!/bin/bash
# Creates a clean, shareable zip of this folder on your Desktop.
#   ./utd-package.sh                 excludes REDCap source, node_modules, test output, edocs/tmp
#   ./utd-package.sh --with-redcap   also includes redcap_source (check REDCap licensing before sharing)
set -e
cd "$(dirname "$0")/.."
NAME=$(basename "$OLDPWD")
OUT="$HOME/Desktop/${NAME}_UTD_$(date +%Y%m%d).zip"
EXCLUDES=(
  "*/.DS_Store" "*/node_modules/*" "$NAME/*.zip" "$NAME/edocs/*" "$NAME/tmp/*"
  "*/cypress/reports/*" "*/mochawesome-report/*" "*/cypress/videos/*" "*/cypress/screenshots/*"
  "*/coverage/*" "$NAME/validation_archive*" "*/cypress.env.json-e" "*/Dockerfile.utd"
)
if [ "$1" != "--with-redcap" ]; then EXCLUDES+=("$NAME/redcap_source/*"); fi
rm -f "$OUT"
zip -r -q "$OUT" "$NAME" -x "${EXCLUDES[@]}"
echo "Created: $OUT"
du -h "$OUT" | cut -f1
echo "Erin: unzip, open START-HERE.md, then run ./utd-run.sh"
