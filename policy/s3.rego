package lab.s3

import rego.v1

required_flags := {
	"block_public_acls",
	"ignore_public_acls",
	"block_public_policy",
	"restrict_public_buckets",
}

default valid_input := false

valid_input if {
	is_object(input)
	is_string(input.format_version)
	regex.match(`^1\.[0-9]+$`, input.format_version)
	input.complete == true
	input.errored == false
	is_array(input.configuration.root_module.resources)
	is_array(input.resource_changes)
	every resource in input.resource_changes {
		is_string(resource.address)
		is_string(resource.name)
		is_string(resource.mode)
		is_string(resource.type)
		resource.change.actions in [["create"], ["update"], ["no-op"], ["delete"], ["delete", "create"], ["create", "delete"], ["read"]]
	}
}

default allow := false

allow if {
	valid_input
	count(violations) == 0
}

decision := {
	"valid_input": valid_input,
	"allow": allow,
	"violations": sort(violations),
}

# The lab evaluates the state after the plan. Pure deletes leave no resource.
present_resources contains resource if {
	valid_input
	some resource in input.resource_changes
	resource.mode == "managed"
	resource.change.actions != ["delete"]
}

buckets contains resource if {
	some resource in present_resources
	resource.type == "aws_s3_bucket"
}

blocks contains resource if {
	some resource in present_resources
	resource.type == "aws_s3_bucket_public_access_block"
}

versioning contains resource if {
	some resource in present_resources
	resource.type == "aws_s3_bucket_versioning"
}

bucket_controls := blocks | versioning

root_resource(resource) if {
	resource.address == sprintf("%s.%s", [resource.type, resource.name])
}

violations contains "Expected a complete Terraform plan JSON document (format 1.x)" if {
	not valid_input
}

violations contains "The lab plan must contain a managed S3 bucket" if {
	valid_input
	count(buckets) == 0
}

violations contains sprintf("%s must be a root S3 resource without count or for_each", [resource.address]) if {
	some resource in (buckets | bucket_controls)
	not root_resource(resource)
}

violations contains sprintf("%s must have exactly one associated public access block", [bucket.address]) if {
	some bucket in buckets
	associated := {block.address | some block in blocks; linked(block, bucket)}
	count(associated) != 1
}

violations contains sprintf("%s must reference a planned S3 bucket", [resource.address]) if {
	some resource in bucket_controls
	not linked_to_any_bucket(resource)
}

violations contains sprintf("%s must have exactly one associated versioning resource", [bucket.address]) if {
	some bucket in buckets
	associated := {resource.address | some resource in versioning; linked(resource, bucket)}
	count(associated) != 1
}

violations contains sprintf("%s.versioning_configuration.status must be known Enabled", [resource.address]) if {
	some resource in versioning
	not versioning_enabled(resource.change)
}

versioning_enabled(change) if {
	[configuration] := change.after.versioning_configuration
	configuration.status == "Enabled"
	is_object(change.after_unknown)
	[unknown] := object.get(change.after_unknown, "versioning_configuration", [{}])
	is_object(unknown)
	object.get(unknown, "status", false) == false
}

violations contains sprintf("%s.%s must be known true", [block.address, flag]) if {
	some block in blocks
	some flag in required_flags
	not known_true(block.change, flag)
}

known_true(change, flag) if {
	is_object(change.after_unknown)
	object.get(change.after_unknown, flag, false) == false
	change.after[flag] == true
}

linked_to_any_bucket(resource) if {
	some bucket in buckets
	linked(resource, bucket)
}

linked(resource, bucket) if {
	root_resource(resource)
	root_resource(bucket)
	some config in input.configuration.root_module.resources
	config.address == resource.address
	references := config.expressions.bucket.references
	is_array(references)
	id_reference := sprintf("%s.id", [bucket.address])
	id_reference in references
	every reference in references {
		reference in {bucket.address, id_reference}
	}
	consistent_target(resource.change, bucket.change)
}

# New bucket names and IDs can be unknown until apply. In that case the exact
# configuration reference above is the available association evidence.
consistent_target(resource, bucket) if {
	resource.after_unknown.bucket == true
	bucket.after_unknown.id == true
}

consistent_target(resource, bucket) if {
	is_object(resource.after_unknown)
	is_object(bucket.after_unknown)
	object.get(resource.after_unknown, "bucket", false) == false
	object.get(bucket.after_unknown, "id", false) == false
	is_string(resource.after.bucket)
	resource.after.bucket != ""
	resource.after.bucket == bucket.after.id
}
