#!/usr/bin/env bash
# verify-zero-cost.sh — prove the tree is clean after cleanup. For the offline
# tier "zero cost" means: no leftover generated artifacts and an empty state.
# Exits non-zero if anything survives, so CI can gate on it.
set -euo pipefail

fail=0

if [ -d generated ] && [ -n "$(ls -A generated 2>/dev/null)" ]; then
  echo "LEFTOVER: generated/ still has files"; fail=1
fi

if [ -f terraform.tfstate ]; then
  count=$(terraform state list 2>/dev/null | wc -l | tr -d ' ')
  if [ "$count" != "0" ]; then
    echo "LEFTOVER: terraform state still tracks $count resource(s)"; fail=1
  fi
fi

if [ "$fail" = "0" ]; then
  echo "OK: tree is clean, no billable or orphaned resource."
fi
exit "$fail"
