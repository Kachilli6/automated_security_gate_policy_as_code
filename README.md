# DevSecOps Automated Security Gate & Policy-as-Code Lab

A university and portfolio project about checking infrastructure changes before they are merged.

**Current status:** the Terraform example is in `configs/`, and the selected Checkov rule has a local pass → fail → pass demonstration. See [STATUS.md](STATUS.md) for verification and review status.

## First presentation milestone

Follow the session-based periods in [project.md](project.md#7-work-plan). With about 5–6 hours per week, build one small S3 Terraform example, demonstrate a Checkov violation and fix locally, and run selected checks on GitHub pull requests. Verify required-check settings and a blocked merge before claiming an enforced gate. OPA/Rego and real Terraform plan evaluation are later extensions. Initial scans do not deploy AWS resources.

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
| [configs/main.tf](configs/main.tf) | Defines the S3 bucket and its Block Public Access settings |
| [configs/versions.tf](configs/versions.tf) | Declares Terraform and AWS provider version constraints |
| [configs/.terraform.lock.hcl](configs/.terraform.lock.hcl) | Records the selected provider version and package checksums |

We will add these files when their implementation begins:

| Planned file | Responsibility |
| --- | --- |
| `.github/workflows/security-checks.yml` | Run the selected checks on pull requests |
| `.checkov.yaml` | Optional shared Checkov configuration, if CLI options become repetitive |
| `policy/s3_policy.rego` and tests | Optional OPA extension after the main demonstration works |

Terraform reads the `.tf` files in `configs/` together. The [Terraform validation](implementation.md#session-2b--terraform-initialization-and-validation) and [Checkov scan](implementation.md#session-3a--local-checkov-install-and-baseline) instructions can be repeated on the Ubuntu VM. The deliberate violation uses a temporary copy outside `configs/`.

## How to work

Read STATUS.md for the next task. Make a small branch, run the relevant check locally, record the actual result in implementation.md, then open a pull request. An insecure example must produce the intended finding; a tool error is not a detected policy violation.

A failed CI job blocks merging only when applicable required-check rules are configured. Passing selected checks does not prove complete security. Earlier detailed plans remain available in Git history.
