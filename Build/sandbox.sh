#!/usr/bin/env bash
# A disposable TYPO3 site with the monolytics extension, in one container with
# SQLite. Used by the smoke check.
#
#   bash Build/sandbox.sh smoke   # install TYPO3 and the extension, check the pages, remove
#   bash Build/sandbox.sh image   # build the PHP image of TYPO3_VERSION and print its id
#
# TYPO3_VERSION picks a supported LTS: 13.4 (the lowest, on the lowest PHP) or
# 14.3 (the newest, on the newest PHP). SANDBOX_NAME and SANDBOX_PORT name the
# container and its port on 127.0.0.1. EXTENSION_DIR installs the extension
# from another absolute folder, such as an unpacked release archive; the default is
# the files of HEAD that Composer users get (git archive, which honours the
# export-ignore lines of .gitattributes). LEAVE_RUNNING=1 keeps the site after
# `smoke`.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCKER_BIN="${DOCKER_BIN:-docker}"
TYPO3_VERSION="${TYPO3_VERSION:-13.4}"
SANDBOX_NAME="${SANDBOX_NAME:-monolytics-typo3-${TYPO3_VERSION//./-}}"
SANDBOX_PORT="${SANDBOX_PORT:-8093}"
EXTENSION_DIR="${EXTENSION_DIR:-}"
SITE_URL="http://127.0.0.1:${SANDBOX_PORT}"

# Each PHP image by the digest of its multi-arch index, and each TYPO3 core by
# its exact release: a tag can move, a digest cannot. Raise them in one change
# with the smoke run on both.
case "${TYPO3_VERSION}" in
  13.4)
    PHP_IMAGE='php:8.2-cli@sha256:82eed64c00d19d2903de7f2ee86d37a9e960d4870947dc16c2f555594f472cbd'
    TYPO3_RELEASE='13.4.41'
    ;;
  14.3)
    PHP_IMAGE='php:8.5-cli@sha256:e33c9c494e41d56e18c4e9609b98dbdeac68682916cd7d2917582492a6e15618'
    TYPO3_RELEASE='14.3.13'
    ;;
  *)
    echo "TYPO3_VERSION must be 13.4 or 14.3, not ${TYPO3_VERSION}." >&2
    exit 2
    ;;
esac

image() {
  "${DOCKER_BIN}" build -q --build-arg "PHP_IMAGE=${PHP_IMAGE}" "${ROOT_DIR}/Build"
}

typo3() {
  "${DOCKER_BIN}" exec -w /site "${SANDBOX_NAME}" "$@"
}

down() {
  "${DOCKER_BIN}" rm -f "${SANDBOX_NAME}" >/dev/null 2>&1 || true
}

fail() {
  echo "TYPO3 ${TYPO3_VERSION} smoke: $1" >&2
  exit 1
}

has() {
  [[ "$1" == *"$2"* ]]
}

# The <head> of the public page, after the site's settings changed.
head_with() {
  typo3 sh -euc "printf '%s\n' \"\$1\" > config/sites/main/settings.yaml && vendor/bin/typo3 cache:flush >/dev/null" \
    sh "$1"
  curl -fsS "${SITE_URL}/" | sed -n '1,/<\/head>/p'
}

up() {
  if curl -s -o /dev/null --max-time 2 "${SITE_URL}/"; then
    echo "Another server already answers on ${SITE_URL}." >&2
    exit 1
  fi
  if [[ -z "${EXTENSION_DIR}" ]]; then
    EXTENSION_DIR="${ROOT_DIR}/.Build/extension"
    rm -rf "${EXTENSION_DIR}"
    mkdir -p "${EXTENSION_DIR}"
    git -C "${ROOT_DIR}" archive --format=tar HEAD | tar -x -C "${EXTENSION_DIR}"
  fi
  local php_image
  php_image="$(image)"
  "${DOCKER_BIN}" run -d --name "${SANDBOX_NAME}" \
    -p "127.0.0.1:${SANDBOX_PORT}:8080" --env COMPOSER_ALLOW_SUPERUSER=1 --workdir /site \
    --mount "type=bind,src=${EXTENSION_DIR},dst=/monolytics,readonly" \
    "${php_image}" sleep infinity >/dev/null
  typo3 sh -euc '
    composer init --no-interaction --name=monolytics/typo3-sandbox --stability=dev --repository="{\"type\":\"path\",\"url\":\"/monolytics\",\"options\":{\"symlink\":false}}" >/dev/null
    composer config allow-plugins.typo3/class-alias-loader true
    composer config allow-plugins.typo3/cms-composer-installers true
    composer require --no-interaction --no-progress --quiet \
      "typo3/cms-core:$1" "typo3/cms-frontend:$1" "typo3/cms-install:$1" "typo3/cms-backend:$1" \
      monolytics/typo3-monolytics:@dev
    vendor/bin/typo3 setup --no-interaction --force --driver=sqlite \
      --admin-username=admin --admin-user-password="Smoke-Sandbox-1!" --admin-email=admin@example.com \
      --project-name="Monolytics sandbox" --create-site="$2/" --server-type=other >/dev/null
    printf "%s\n" "<?php" "\$GLOBALS[\"TYPO3_CONF_VARS\"][\"SYS\"][\"trustedHostsPattern\"] = \".*\";" > config/system/additional.php
    sed -i "/^dependencies:/d" config/sites/main/config.yaml
    printf "%s\n" "dependencies:" "  - monolytics/monolytics" >> config/sites/main/config.yaml
  ' sh "${TYPO3_RELEASE}" "${SITE_URL}"
  "${DOCKER_BIN}" exec -d -w /site "${SANDBOX_NAME}" php -S 0.0.0.0:8080 -t public
  for _ in $(seq 1 30); do
    if curl -fs -o /dev/null "${SITE_URL}/"; then
      echo "TYPO3 ${TYPO3_RELEASE} sandbox with monolytics at ${SITE_URL}"
      return
    fi
    sleep 1
  done
  echo "The sandbox does not answer on ${SITE_URL}." >&2
  exit 1
}

smoke() {
  trap '[[ "${LEAVE_RUNNING:-0}" == 1 ]] || down' EXIT
  up

  has "$(head_with 'monolytics: {}')" 'tracker.js' \
    && fail 'a site without a domain code loads the tracker.'

  local head
  head="$(head_with 'monolytics: { domainCode: " smoke-code " }')"
  has "${head}" 'windowArg._monolyticsSettings = {"domainCode":"smoke-code","installSource":"typo3"};' \
    || fail 'the <head> has no settings with the trimmed code and installSource typo3.'
  has "${head}" "})(window, document, 'https://cloud.monolytics.app/tracker.js');" \
    || fail 'the <head> does not load the tracker loader.'

  has "$(head_with 'monolytics: { domainCode: smoke-code, waitForConsent: true }')" \
    '_monolyticsSettings = {"domainCode":"smoke-code","installSource":"typo3","isTrackingEnabled":false};' \
    || fail 'waiting for consent does not start with tracking off.'

  has "$(curl -fsS "${SITE_URL}/typo3/?id=1")" 'tracker.js' && fail 'the TYPO3 backend loads the tracker.'
  echo "TYPO3 ${TYPO3_RELEASE} smoke passed at ${SITE_URL}"
}

case "${1:-}" in
  image) image ;;
  smoke) smoke ;;
  *)
    echo 'Usage: sandbox.sh image|smoke' >&2
    exit 2
    ;;
esac
