package lab.s3_test

import data.lab.s3
import rego.v1

# Synthetic plan-shaped values for unit tests. Terraform-generated plans are
# exercised separately by scripts/test-s3-plan.sh.
bucket := {
	"address": "aws_s3_bucket.lab",
	"mode": "managed",
	"type": "aws_s3_bucket",
	"name": "lab",
	"change": {
		"actions": ["create"],
		"after": {},
		"after_unknown": {"id": true},
	},
}

block := {
	"address": "aws_s3_bucket_public_access_block.lab",
	"mode": "managed",
	"type": "aws_s3_bucket_public_access_block",
	"name": "lab",
	"change": {
		"actions": ["create"],
		"after": {
			"block_public_acls": true,
			"ignore_public_acls": true,
			"block_public_policy": true,
			"restrict_public_buckets": true,
		},
		"after_unknown": {"bucket": true},
	},
}

versioning := {
	"address": "aws_s3_bucket_versioning.lab",
	"mode": "managed",
	"type": "aws_s3_bucket_versioning",
	"name": "lab",
	"change": {
		"actions": ["create"],
		"after": {"versioning_configuration": [{"status": "Enabled"}]},
		"after_unknown": {"bucket": true, "versioning_configuration": [{}]},
	},
}

compliant := {
	"format_version": "1.2",
	"complete": true,
	"errored": false,
	"configuration": {"root_module": {"resources": [
		{
			"address": block.address,
			"expressions": {"bucket": {"references": [sprintf("%s.id", [bucket.address]), bucket.address]}},
		},
		{
			"address": versioning.address,
			"expressions": {"bucket": {"references": [sprintf("%s.id", [bucket.address]), bucket.address]}},
		},
	]}},
	"resource_changes": [bucket, block, versioning],
}

flags_path := "/resource_changes/1/change/after"
refs_path := "/configuration/root_module/resources/0/expressions/bucket/references"

test_compliant_plan_with_unknown_bucket_id if {
	s3.decision == {"valid_input": true, "allow": true, "violations": []} with input as compliant
}

test_each_false_flag_is_denied if {
	every flag in object.keys(block.change.after) {
		plan := json.patch(compliant, [{"op": "replace", "path": sprintf("%s/%s", [flags_path, flag]), "value": false}])
		result := s3.decision with input as plan
		not result.allow
		result.violations == [sprintf("%s.%s must be known true", [block.address, flag])]
	}
}

test_missing_flag_is_denied if {
	plan := json.patch(compliant, [{"op": "remove", "path": sprintf("%s/block_public_acls", [flags_path])}])
	result := s3.decision with input as plan
	not result.allow
	result.violations == [sprintf("%s.block_public_acls must be known true", [block.address])]
}

test_unknown_flag_is_denied_even_if_after_is_true if {
	plan := json.patch(compliant, [{"op": "add", "path": "/resource_changes/1/change/after_unknown/block_public_acls", "value": true}])
	result := s3.decision with input as plan
	not result.allow
	result.violations == [sprintf("%s.block_public_acls must be known true", [block.address])]
}

test_missing_public_access_block_is_denied if {
	plan := object.union(compliant, {"resource_changes": [bucket, versioning]})
	result := s3.decision with input as plan
	not result.allow
	result.violations == [sprintf("%s must have exactly one associated public access block", [bucket.address])]
}

test_second_bucket_cannot_borrow_first_buckets_block if {
	second_bucket := object.union(bucket, {"address": "aws_s3_bucket.other", "name": "other"})
	plan := object.union(compliant, {"resource_changes": [bucket, block, versioning, second_bucket]})
	result := s3.decision with input as plan
	not result.allow
	result.violations == [
		"aws_s3_bucket.other must have exactly one associated public access block",
		"aws_s3_bucket.other must have exactly one associated versioning resource",
	]
}

test_reference_to_different_bucket_is_denied if {
	plan := json.patch(compliant, [{"op": "replace", "path": refs_path, "value": ["aws_s3_bucket.lab_other.id"]}])
	result := s3.decision with input as plan
	not result.allow
	sprintf("%s must reference a planned S3 bucket", [block.address]) in result.violations
}

test_other_reference_cannot_hide_in_bucket_expression if {
	plan := json.patch(compliant, [{"op": "add", "path": sprintf("%s/-", [refs_path]), "value": "var.redirect"}])
	result := s3.decision with input as plan
	not result.allow
	sprintf("%s must reference a planned S3 bucket", [block.address]) in result.violations
}

known_plan(target) := plan if {
	plan := json.patch(compliant, [
		{"op": "replace", "path": "/resource_changes/0/change/after_unknown", "value": {}},
		{"op": "add", "path": "/resource_changes/0/change/after/id", "value": "lab-bucket"},
		{"op": "replace", "path": "/resource_changes/1/change/after_unknown", "value": {}},
		{"op": "add", "path": sprintf("%s/bucket", [flags_path]), "value": target},
		{"op": "remove", "path": "/resource_changes/2/change/after_unknown/bucket"},
		{"op": "add", "path": "/resource_changes/2/change/after/bucket", "value": "lab-bucket"},
	])
}

test_matching_known_target_is_allowed if {
	plan := known_plan("lab-bucket")
	s3.allow with input as plan
}

test_wrong_known_target_is_denied if {
	plan := known_plan("other-bucket")
	result := s3.decision with input as plan
	not result.allow
	sprintf("%s must reference a planned S3 bucket", [block.address]) in result.violations
}

test_deleted_block_does_not_protect_live_bucket if {
	plan := json.patch(compliant, [{"op": "replace", "path": "/resource_changes/1/change/actions", "value": ["delete"]}])
	result := s3.decision with input as plan
	not result.allow
	result.violations == [sprintf("%s must have exactly one associated public access block", [bucket.address])]
}

test_missing_or_deleted_versioning_is_denied if {
	every patch in [
		{"op": "remove", "path": "/resource_changes/2"},
		{"op": "replace", "path": "/resource_changes/2/change/actions", "value": ["delete"]},
	] {
		plan := json.patch(compliant, [patch])
		result := s3.decision with input as plan
		not result.allow
		result.violations == ["aws_s3_bucket.lab must have exactly one associated versioning resource"]
	}
}

test_unknown_versioning_status_is_denied if {
	every patch in [
		{"op": "add", "path": "/resource_changes/2/change/after_unknown/versioning_configuration/0/status", "value": true},
		{"op": "replace", "path": "/resource_changes/2/change/after_unknown/versioning_configuration", "value": true},
	] {
		plan := json.patch(compliant, [patch])
		result := s3.decision with input as plan
		not result.allow
		result.violations == ["aws_s3_bucket_versioning.lab.versioning_configuration.status must be known Enabled"]
	}
}

test_invalid_partial_or_empty_plan_is_denied if {
	every plan in [{}, object.union(compliant, {"complete": false}), object.union(compliant, {"format_version": "2.0"})] {
		result := s3.decision with input as plan
		result.valid_input == false
		not result.allow
	}
	empty := object.union(compliant, {"resource_changes": []})
	result := s3.decision with input as empty
	result.valid_input
	not result.allow
	result.violations == ["The lab plan must contain a managed S3 bucket"]
}
