#!/usr/bin/env bash
# Checks the PHP side on the lowest supported PHP (the TYPO3 13.4 image of
# sandbox.sh): composer.json, the syntax of every PHP file and the unit tests.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCKER_BIN="${DOCKER_BIN:-docker}"
image="$(TYPO3_VERSION=13.4 bash "${ROOT_DIR}/Build/sandbox.sh" image)"

"${DOCKER_BIN}" run --rm --user "$(id -u):$(id -g)" --env HOME=/tmp \
  --mount "type=bind,src=${ROOT_DIR},dst=/app" --workdir /app "${image}" sh -euc '
    composer validate --strict
    composer install --no-interaction --no-progress
    find Classes Tests ext_emconf.php -name "*.php" -print0 | xargs -0 -n 1 php -l
    vendor/bin/phpunit
  '
