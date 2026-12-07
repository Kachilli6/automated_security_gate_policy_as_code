# Implementation and results

## Current progress

Session 1A completed: the Ubuntu development environment,
installed tools, local repository and branches were inspected.

Session 1B was completed when [PR #12](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/12) merged.

Period 2 adds a Terraform S3 example. Checkov, policy tests and CI are later sessions.

## Environment

Environment verified on 2026-12-07 on the student Ubuntu VM.

| Component | Version / result |
| --- | --- |
| Operating system | Ubuntu 26.04.1 LTS |
| Kernel | 7.0.0-44-generic |
| Architecture | x86_64 |
| Shell | Bash |
| CPU | 2 vCPU |
| RAM | 3.3 GiB |
| Swap | 3.8 GiB |
| Available disk space | 22 GiB |
| Git | 2.53.0 |
| System Python | 3.14.4 |
| System pip | Not available |
| uv | 0.13.10 |
| uv-managed Python | 3.12.16 |
| uv-installed tools | None |
| Terraform | Not available in PATH |
| Checkov | Not available in PATH |
| OPA | Not available in PATH; optional |
| GitHub CLI | Not available in PATH |
| curl | 8.18.0 |

### Python environment strategy

Use uv with Python 3.12.16 to manage an isolated project
environment for Checkov and its dependencies.

The system Python 3.14.4 will remain unchanged.
No system-wide pip installation is required.

The project virtual environment has not been created yet.
Checkov installation and compatibility testing are planned
for Session 3A.

### Repository environment

- Remote: GitHub via HTTPS.
- Base commit: 81bff62.
- Working branch: docs/period-1-environment.
- Initial working tree: clean.
- Local main synchronized with origin/main.
- Git author identity configured locally.
- Push authentication not yet verified.
## Setup sequence

1. Clone/update the repository and create a working branch.
2. Verify tools and record versions.
3. Add a small Terraform root under configs; initialize and validate it.
4. Commit the provider lock file once generated.
5. Select a few Checkov checks and record their exact IDs and purpose below.
6. Test a compliant example, a deliberate violation, and its fix.
7. Automate the same checks on pull requests.
8. Verify required-check settings and blocked merging separately.

No terraform apply is planned. Terraform planning and OPA integration are later tasks.

## Selected checks

Not selected yet. For each check, record its ID, meaning, tool version, target resource, and the example that proves it works. Start with public-access blocking and/or versioning. Do not label every Checkov rule a CIS control.

## Test results

| Scenario | Expected result | Actual result |
| --- | --- | --- |
| Configuration meeting selected checks | Pass | Not run |
| One deliberate violation | Fail with the expected finding | Not run |
| Violation corrected | Pass | Not run |
| Scanner cannot run or configuration cannot be read | Failed check, not a successful scan | Not run |
| Failing PR with required-check enforcement | Merge blocked | Not run |

An empty scan is not evidence of compliance. A tool crash is not proof that a policy detected a violation.

## Session record

### Session 1A — Environment inspection

Date: 2026-12-07

Execution environment: student Ubuntu VM.

Commands executed:

- cat /etc/os-release
- uname -r
- uname -m
- nproc
- free -h
- df -h /
- git --version
- python3 --version
- python3 -m pip --version
- terraform version
- checkov --version
- opa version
- gh --version
- curl --version
- git status
- git branch -a
- git remote -v
- git log --oneline -5
- command -v uv
- uv --version
- uv python list --only-installed
- python3.12 --version
- uv tool list

Expected result:
Identify the current development environment, available
tools, missing dependencies and repository state.

Actual result:
Ubuntu and hardware resources were verified.
Git, uv and two Python versions are available.
Terraform and Checkov are not yet available.
The repository was inspected successfully.

Status: Completed.

### Session 1B — Git workflow

Date: 2026-12-07

Commands executed:

- git switch main
- git pull --ff-only origin main
- git switch -c docs/period-1-environment
- git status
- git branch -vv
- git config --local user.name
- git config --local user.email

Actual result:
The main branch was synchronized successfully.
The documentation branch was created.
Git author identity was configured locally.

Commit `5ce0672` was pushed and merged through [PR #12](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/12).

Status: Completed.

### Session 2A — S3 Block Public Access

`configs/main.tf` defines one S3 bucket. The `bucket_prefix` lets Terraform generate a bucket name with the lab prefix if deployed later. The separate Block Public Access resource uses `aws_s3_bucket.lab.id` to target that bucket, which also gives Terraform a dependency on the bucket.

| Setting | Effect |
| --- | --- |
| `block_public_acls` | Reject new requests that set a public access control list (ACL). |
| `ignore_public_acls` | Ignore public access granted by existing ACLs. |
| `block_public_policy` | Reject a new or updated bucket policy that grants public access. |
| `restrict_public_buckets` | When the bucket has a public policy, restrict access to authorized principals in the bucket owner's account and AWS services. |

See the [AWS provider resource documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block).

### Session 2B — Terraform initialization and validation

Use [HashiCorp's Terraform 1.14.7 release](https://releases.hashicorp.com/terraform/1.14.7/) to install the Linux AMD64 CLI on the student VM. The example accepts Terraform 1.14 patch releases from 1.14.7 onward. It accepts AWS provider 6.75 patch releases, with the exact selection recorded in the lock file.

Run these from the repository root after installing Terraform. Initialization downloads the provider, formatting normalizes the HCL, and validation checks the configuration using the provider schema. These steps require no AWS credentials.

```sh
terraform version
terraform -chdir=configs init -backend=false -input=false -lockfile=readonly
terraform -chdir=configs fmt -check -diff
terraform -chdir=configs validate
cat configs/.terraform.lock.hcl
```

Assistant environment evidence, 2026-12-07, Linux AMD64, Terraform 1.14.7.

| Command | Observed result |
| --- | --- |
| `terraform -chdir=configs init -backend=false -input=false -no-color` | Exit 0 with registry access. Installed AWS provider 6.75.0, signed by HashiCorp, and generated the lock file. |
| `terraform -chdir=configs fmt` and `terraform -chdir=configs fmt -check -diff` | Both exited 0. The check reported no diffs. |
| `terraform -chdir=configs validate -no-color` | Exit 0 with the provider's local socket available. Terraform reported `Success! The configuration is valid.` |
| `terraform -chdir=configs init -backend=false -input=false -lockfile=readonly -no-color` | Exit 0. Terraform reused AWS provider 6.75.0 from the lock file. |

The generated lock entry names `registry.terraform.io/hashicorp/aws`, records `6.75.0` under the `~> 6.75.0` constraint, and includes one `h1:` content checksum and 16 `zh:` archive checksums. Git tracks the lock file and ignores the downloaded `.terraform/` directory. No plan or deployment was run. Student-VM verification is pending.

Copy this short entry after real work:
- Date and task:
- Commit / PR:
- Where run: student VM or assistant environment:
- Tool versions and commands:
- Expected result:
- Actual result, finding IDs, and exit code:
- Evidence or Actions run link:
- What I learned and next step:

Store only useful sanitized logs/screenshots under docs/evidence when they exist. Do not commit raw plans, state, credentials, or sensitive output.



## Presentation rehearsal

Show the configuration, explain one selected rule, demonstrate a failed check, fix the violation, and show it passing. Demonstrate merge blocking only if verified. Explain remaining limitations and repeat from a clean checkout before presenting.
