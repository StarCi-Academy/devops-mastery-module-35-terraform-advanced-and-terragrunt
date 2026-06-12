#!/usr/bin/env bash
# check-suppressions.sh <dir>
# Fails (exit 1) if any tfsec/checkov inline suppression is missing a reason.
# A valid suppression carries a trailing ":<reason>" / "reason:<text>" comment,
# e.g. `#tfsec:ignore:aws-s3-... reason: demo bucket` or
#      `#checkov:skip=CKV_AWS_18:demo bucket only`.
set -euo pipefail

dir="${1:-.}"
bad=0

# tfsec: pattern is #tfsec:ignore:<id>[ reason: ...]; a reason must follow.
while IFS= read -r line; do
  if ! grep -Eq 'reason:[[:space:]]*[^[:space:]]' <<<"$line"; then
    echo "FAIL suppression without reason: $line"
    bad=1
  fi
done < <(grep -rho '#tfsec:ignore:[^"]*' "$dir" || true)

# checkov: pattern is #checkov:skip=<id>:<reason>; text after the colon required.
while IFS= read -r line; do
  if ! grep -Eq '#checkov:skip=[^:]+:[^[:space:]].*' <<<"$line"; then
    echo "FAIL suppression without reason: $line"
    bad=1
  fi
done < <(grep -rho '#checkov:skip=[^"]*' "$dir" || true)

if [ "$bad" -eq 0 ]; then
  echo "All suppressions carry a reason."
fi
exit "$bad"
