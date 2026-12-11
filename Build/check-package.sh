#!/usr/bin/env bash
# Fails when a package carries anything but the extension's own files. Reads
# the package's paths, one per line, on stdin:
#
#   git archive --format=tar HEAD | tar -t | bash Build/check-package.sh
#   unzip -Z1 monolytics_1.2.0.zip | bash Build/check-package.sh
set -euo pipefail

product='^((Classes|Configuration|Resources)/([^/.][^/]*/)*([^/.][^/]*)?|LICENSE\.txt|README\.md|composer\.json|ext_emconf\.php)$'
paths="$(cat)"
foreign="$(grep -Ev "${product}" <<< "${paths}" || true)"
if [[ -n "${foreign}" ]]; then
  echo "The package carries files that are not the extension's:" >&2
  echo "${foreign}" >&2
  exit 1
fi
grep -qx 'ext_emconf.php' <<< "${paths}" || { echo 'The package has no ext_emconf.php.' >&2; exit 1; }
