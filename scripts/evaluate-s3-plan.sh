#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || ! -f ${1:-} ]]; then
  echo "Usage: bash scripts/evaluate-s3-plan.sh PATH_TO_PLAN_JSON" >&2
  exit 2
fi

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

if ! decision=$(opa eval --strict --strict-builtin-errors --fail --format raw \
  --data "$repo_dir/policy/s3.rego" --input "$1" 'data.lab.s3.decision'); then
  echo "OPA could not evaluate the Terraform plan input" >&2
  exit 2
fi

if ! jq -es 'length == 1 and (.[0] |
  type == "object" and .valid_input == true and (.allow | type == "boolean")
  and (.violations | type == "array")
  and (.allow == (.violations | length == 0)))' <<< "$decision" >/dev/null; then
  echo "Expected a valid Terraform plan and a consistent OPA decision" >&2
  exit 2
fi

jq -c . <<< "$decision"
if ! jq -e '.allow == true' <<< "$decision" >/dev/null; then
  exit 1
fi
