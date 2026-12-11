#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir "$scratch/home"

shopt -s nullglob
cp "$repo_dir"/configs/*.tf "$repo_dir"/configs/*.tf.json "$repo_dir/configs/.terraform.lock.hcl" "$scratch/"

cat > "$scratch/offline.tf" <<'HCL'
provider "aws" {
  region                      = "us-east-1"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    s3  = "http://127.0.0.1:1"
    sts = "http://127.0.0.1:1"
  }
}
HCL

# Isolate Terraform from the caller's AWS credentials, Terraform CLI settings,
# and local AWS files. Registry access is needed to install the provider.
tf() {
  env -i "PATH=$PATH" "HOME=$scratch/home" TF_IN_AUTOMATION=1 CHECKPOINT_DISABLE=1 \
    AWS_ACCESS_KEY_ID=unused AWS_SECRET_ACCESS_KEY=unused AWS_EC2_METADATA_DISABLED=true \
    AWS_ENDPOINT_URL=http://127.0.0.1:1 terraform -chdir="$scratch" "$@"
}

generate_plan() {
  if ! tf plan -input=false -refresh=false -no-color -out=lab.tfplan > "$scratch/plan.log"; then
    echo "Terraform could not produce the $1 plan" >&2
    exit 2
  fi
  if ! tf show -json lab.tfplan > "$scratch/plan.json"; then
    echo "Terraform could not export the $1 plan as JSON" >&2
    exit 2
  fi
}

verify_decision() {
  local label=$1 expected_exit=$2 expected_message=${3:-}
  local actual_exit=0 decision
  decision=$(bash "$repo_dir/scripts/evaluate-s3-plan.sh" "$scratch/plan.json") || actual_exit=$?
  if [[ $actual_exit -ne $expected_exit ]]; then
    printf '%s: expected exit %s, got %s\n%s\n' "$label" "$expected_exit" "$actual_exit" "$decision" >&2
    exit 1
  fi
  if [[ $expected_exit -eq 1 ]]; then
    jq -e --arg message "$expected_message" '.violations == [$message]' <<< "$decision" >/dev/null
  fi
  printf '%s: exit %s %s\n' "$label" "$actual_exit" "$decision"
}

override_public_acls() {
  cat > "$scratch/scenario_override.tf" <<HCL
resource "aws_s3_bucket_public_access_block" "lab" {
  block_public_acls = $1
}
HCL
}

tf init -backend=false -input=false -lockfile=readonly -no-color

generate_plan baseline
jq -e '[
  .resource_changes[]
  | select(.address == "aws_s3_bucket_public_access_block.lab")
  | .change.after_unknown.bucket
] == [true]' "$scratch/plan.json" >/dev/null
verify_decision "Baseline plan with an unknown bucket ID" 0

expected_message='aws_s3_bucket_public_access_block.lab.block_public_acls must be known true'
override_public_acls false
generate_plan violation
jq -e '[
  .resource_changes[]
  | select(.address == "aws_s3_bucket_public_access_block.lab")
  | .change.after.block_public_acls
] == [false]' "$scratch/plan.json" >/dev/null
verify_decision "Plan with public ACL blocking disabled" 1 "$expected_message"

override_public_acls 'aws_s3_bucket.lab.id != ""'
generate_plan unknown
jq -e '[
  .resource_changes[]
  | select(.address == "aws_s3_bucket_public_access_block.lab")
  | .change.after_unknown.block_public_acls
] == [true]' "$scratch/plan.json" >/dev/null
verify_decision "Plan with an unknown security flag" 1 "$expected_message"

cat > "$scratch/scenario_override.tf" <<'HCL'
resource "aws_s3_bucket_versioning" "lab" {
  versioning_configuration {
    status = "Suspended"
  }
}
HCL
generate_plan suspended-versioning
jq -e '[
  .resource_changes[]
  | select(.address == "aws_s3_bucket_versioning.lab")
  | .change.after.versioning_configuration[0].status
] == ["Suspended"]' "$scratch/plan.json" >/dev/null
verify_decision "Plan with versioning suspended" 1 \
  'aws_s3_bucket_versioning.lab.versioning_configuration.status must be known Enabled'

# Empty only the temporary override to restore the baseline configuration.
: > "$scratch/scenario_override.tf"
generate_plan restored-versioning
verify_decision "Plan with versioning restored" 0

printf '{}\n' > "$scratch/plan.json"
verify_decision "JSON that is not a Terraform plan" 2
printf '{broken\n' > "$scratch/plan.json"
verify_decision "Malformed JSON" 2
