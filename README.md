# DevSecOps Automated Security Gate & Policy-as-Code Lab

A university and portfolio project about checking infrastructure changes before they are merged.

The lab checks a small S3 Terraform configuration locally and on GitHub pull requests. Both Checkov and OPA must pass before merging a pull request into `main`. OPA evaluates all four public-access flags and checks that each planned bucket has versioning enabled. See [STATUS.md](STATUS.md) for verification and review status.

## First presentation milestone

The [presentation rehearsal](implementation.md#session-6b--presentation-rehearsal) walks through the Terraform example, the Checkov violation and fix, and the GitHub merge-gate evidence. The [Period 7 notes](implementation.md#period-7--opa-on-terraform-plans) explain the custom policy extension and how to repeat its tests.

## Repository map

| File | Responsibility |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Short assistant working rules and pointers |
| [STATUS.md](STATUS.md) | Verified progress, next task, and blockers |
| [project.md](project.md) | Instructor requirements, research, scope, and schedule |
| [implementation.md](implementation.md) | Actual setup commands, tool versions, results, and evidence |
| [troubleshooting.md](troubleshooting.md) | Reproduced errors and verified fixes |
| [README.md](README.md) | Project overview and navigation |
| [.gitignore](.gitignore) | Excludes state, plans, credentials, and generated files |
| [configs/main.tf](configs/main.tf) | Defines the S3 bucket, Block Public Access settings, and versioning |
| [configs/versions.tf](configs/versions.tf) | Declares Terraform and AWS provider version constraints |
| [configs/.terraform.lock.hcl](configs/.terraform.lock.hcl) | Records the selected provider version and package checksums |
| [.github/workflows/security-checks.yml](.github/workflows/security-checks.yml) | Runs Checkov and the OPA plan suite on pull requests |
| [policy/s3.rego](policy/s3.rego) and [policy/s3_test.rego](policy/s3_test.rego) | Define the S3 rule and test it with synthetic inputs |
| [scripts/evaluate-s3-plan.sh](scripts/evaluate-s3-plan.sh) | Evaluate one plan JSON file and return allow, deny, or execution error |
| [scripts/test-s3-plan.sh](scripts/test-s3-plan.sh) | Generate and verify safe, violating, and unknown-value plans in a disposable directory |

Terraform reads the `.tf` files in `configs/` together. The [Terraform validation](implementation.md#session-2b--terraform-initialization-and-validation) and [Checkov scan](implementation.md#session-3a--local-checkov-install-and-baseline) instructions can be repeated on the Ubuntu VM. The deliberate violation uses a temporary copy outside `configs/`.

## How to work

Read STATUS.md for the next task. Make a small branch, run the relevant check locally, record the actual result in implementation.md, then open a pull request. An insecure example must produce the intended finding; a tool error is not a detected policy violation.

A failed CI job blocks merging only when applicable required-check rules are configured. Passing selected checks does not prove complete security. Earlier detailed plans remain available in Git history.
