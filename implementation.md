# Implementation and results

## Current progress

Session 1A completed: the Ubuntu development environment,
installed tools, local repository and branches were inspected.

Session 1B was completed when [PR #12](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/12) merged.

Period 2 added the Terraform S3 example and merged in [PR #13](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/13). Period 3 verified the first local Checkov rule in the assistant environment.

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

The Session 1A VM baseline predates the isolated Checkov installation tested in the assistant environment during Session 3A.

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

`CKV_AWS_53` checks that `block_public_acls` is enabled on `aws_s3_bucket_public_access_block`. Checkov 3.2.495 evaluated it on `aws_s3_bucket_public_access_block.lab`. This covers the one setting changed in Session 3B.

## Test results

| Scenario | Expected result | Actual result |
| --- | --- | --- |
| Configuration meeting selected checks | Pass | Exit 0, 1 pass on `CKV_AWS_53` |
| One deliberate violation | Fail with the expected finding | Exit 1, 1 failure on `CKV_AWS_53`, zero parse errors |
| Violation corrected | Pass | Exit 0, 1 pass on `CKV_AWS_53`, zero parse errors |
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

The generated lock entry names `registry.terraform.io/hashicorp/aws`, records `6.75.0` under the `~> 6.75.0` constraint, and includes one `h1:` content checksum and 16 `zh:` archive checksums. Git tracks the lock file and ignores the downloaded `.terraform/` directory. No plan or deployment was run.

### Session 3A — Local Checkov install and baseline

Verified on 2026-12-07 in the assistant environment using uv 0.13.10, Python 3.12.16, and Checkov 3.2.495. From the repository root, run:

```sh
uv venv --python 3.12.16 .venv
uv pip install --python .venv/bin/python 'checkov==3.2.495'
.venv/bin/checkov --version
.venv/bin/checkov --directory configs --framework terraform --check CKV_AWS_53 --skip-download --compact
```

`--framework terraform` selects Terraform configuration scanning. `--check` selects the rule ID, and `--skip-download` uses the built-in policy without downloading platform data. The baseline exited 0 with one pass and zero failures or skips. The result named `CKV_AWS_53`, resource `aws_s3_bucket_public_access_block.lab`, and `main.tf:5–12`.

### Session 3B — Controlled violation and fix

From the same repository root, copy the Terraform example to a temporary directory and change only `block_public_acls`.

```sh
demo_dir=$(mktemp -d)
cp configs/main.tf "$demo_dir/main.tf"
sed -i 's/block_public_acls       = true/block_public_acls       = false/' "$demo_dir/main.tf"
.venv/bin/checkov --directory "$demo_dir" --framework terraform --check CKV_AWS_53 --skip-download --output json
echo $?
```

The scan exited 1 with exactly one failed result for `CKV_AWS_53` on `aws_s3_bucket_public_access_block.lab`, zero passes, zero skips, and zero parsing errors. Confirm the check ID and resource in `results.failed_checks` before treating exit 1 as the expected failure.

```sh
sed -i 's/block_public_acls       = false/block_public_acls       = true/' "$demo_dir/main.tf"
cmp configs/main.tf "$demo_dir/main.tf"
.venv/bin/checkov --directory "$demo_dir" --framework terraform --check CKV_AWS_53 --skip-download --output json
echo $?
```

The fixed copy matched `configs/main.tf` byte for byte. Checkov exited 0 with exactly one pass on the same check and resource, zero failures, zero skips, and zero parsing errors. A final scan of `configs/` also exited 0. The scans used static HCL and required no AWS deployment.

### Student VM reproduction — Sessions 2B, 3A and 3B

On 2026-12-07, Codex ran these checks directly on the student VMware VM (Ubuntu 26.04.1 LTS, x86_64) at `0d5d446`. The version commands all exited 0. The run reused Terraform 1.14.7 at `/tmp/devsecops-tf-1.14.7/terraform` and Checkov 3.2.495 in `.venv`, with Python 3.12.16 and uv 0.13.10.

| Terraform command | Exit | Result |
| --- | --- | --- |
| `terraform -chdir=configs init -backend=false -input=false -lockfile=readonly -no-color` | 0 | Reused locked AWS provider 6.75.0 |
| `terraform -chdir=configs fmt -check -diff` | 0 | No formatting differences |
| `terraform -chdir=configs validate -no-color` | 0 | Configuration valid |

Each scan used `.venv/bin/checkov --directory "$scan_dir" --framework terraform --check CKV_AWS_53 --skip-download --output json`. The JSON identified `CKV_AWS_53` on `aws_s3_bucket_public_access_block.lab` at `main.tf:5–12` in all four runs.

| Scan directory and change | Exit | Passed | Failed | Skipped | Parse errors |
| --- | --- | --- | --- | --- | --- |
| `configs/` baseline | 0 | 1 | 0 | 0 | 0 |
| Temporary copy with `block_public_acls = false` | 1 | 0 | 1 | 0 | 0 |
| Temporary copy restored to `true` | 0 | 1 | 0 | 0 | 0 |
| `configs/` final scan | 0 | 1 | 0 | 0 | 0 |

`cmp` exited 0 for the restored copy and `git diff --exit-code HEAD -- configs` exited 0. The temporary copy was removed. No AWS resources were deployed.

### Session 4A — Checkov on pull requests

`.github/workflows/security-checks.yml` runs on `pull_request` with read-only repository access and no AWS credentials. It uses an Ubuntu 24.04 runner, Python 3.12.16, Checkov 3.2.495, and action commit SHAs. The job runs `checkov --directory configs --framework terraform --check CKV_AWS_53 --skip-download --compact` so a failed check gives the job a failing exit code.

On 2026-12-07, `gh run watch 47826864482 --exit-status` exited 0 for [PR #15's hosted run](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/47826864482) at `49375eb`. The job log showed Checkov 3.2.495 and one pass, zero failures, and zero skips. The pass was `CKV_AWS_53` on `aws_s3_bucket_public_access_block.lab` at `main.tf:5–12`.

### Session 4B — Expected PR failure and correction

On 2026-12-07, the [same PR](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/15) ran Checkov 3.2.495 on GitHub-hosted runners for all three revisions below. A temporary `git worktree add --detach` checkout kept the student VM's working copy passing. In that checkout, the demonstration set `block_public_acls = false`, restored it to `true`, and pushed each commit with `git push origin HEAD:refs/heads/lab/session-4a-checkov-pr`.

| PR revision | Scan exit | Pass / fail / skip | GitHub Actions |
| --- | --- | --- | --- |
| `3f41e84` passing baseline | 0 | 1 / 0 / 0 | [Baseline run](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/47827094406) |
| `3cdd82b` with public ACL blocking disabled | 1 | 0 / 1 / 0 | [Expected failure](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/47827925060) |
| `bebc074` with public ACL blocking restored | 0 | 1 / 0 / 0 | [Corrected run](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/47828106109) |

`gh run watch <run-id> --exit-status` reported failure for the violation and success for the correction. The job logs identified `CKV_AWS_53` on `aws_s3_bucket_public_access_block.lab` at `main.tf:5–12`. The corrected configuration and workflow matched the baseline. No AWS resources were deployed. Required-check merge enforcement remains unverified.

### Session 5A — Require the Checkov job

Using GitHub CLI from the terminal, read the successful check with `gh api repos/{owner}/{repo}/check-runs/146660431254`. GitHub returned the context `Checkov S3 public access` and the GitHub Actions app ID `15368`.

Created the [Require Checkov on main ruleset](https://github.com/Kachilli6/automated_security_gate_policy_as_code/rules/29017605) with `gh api --method POST repos/{owner}/{repo}/rulesets --input /tmp/devsecops-session-5a-ruleset.json`. Its only rule is `required_status_checks`, with the exact context and app ID above. The ruleset is active on `refs/heads/main`, has an empty bypass list, and leaves the optional up-to-date-branch requirement off.

Both readback commands exited 0. `gh api repos/{owner}/{repo}/rulesets/29017605` confirmed the settings and `gh api repos/{owner}/{repo}/rules/branches/main` returned the active required check. Administrators can edit the ruleset. Session 5B will verify the outcome when a failing PR attempts to merge under the active rule.

`gh pr checks 16 --required --watch --interval 10` exited 0 and showed the [required Checkov job passing](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48060931116/job/147458488626). See [the CLI troubleshooting entry](troubleshooting.md#github-cli-rejected-the-json-flag-for-pr-checks) for the flag error and fix.

### Session 5B — Verify the required check blocks merging

On 2026-12-08, [PR #17](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/17) targeted `main` under active ruleset `29017605`. The authenticated account had the `ADMIN` repository role and the ruleset's bypass list was empty. A temporary worktree isolated the deliberate change from the student's checkout.

On revision `21f59bc`, `block_public_acls = false` produced [one Checkov 3.2.495 failure](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48063369785) and process exit 1. The log identified `CKV_AWS_53` on `aws_s3_bucket_public_access_block.lab` at `main.tf:5–12`. `gh pr checks 17 --required --watch --interval 10` exited 1 and listed the failed job. `gh pr view 17 --json isDraft,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup` showed an open, non-draft PR with `mergeable: MERGEABLE` and `mergeStateStatus: BLOCKED`. GitHub could combine the commits without a conflict, but the required check blocked the merge.

On revision `66d6f2e`, restoring `block_public_acls = true` gave [one pass and zero failures or skips](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48063577135) for the same check and resource. `gh pr checks 17 --required` exited 0. GitHub returned `mergeStateStatus: CLEAN` for the corrected revision. `git diff --exit-code origin/main -- configs .github/workflows/security-checks.yml` confirmed the restored configuration and workflow matched the base. The evidence is GitHub's reported merge eligibility for both revisions. No merge request was submitted and no AWS resources were deployed.

### Session 6A — Reproduce from a fresh checkout

On 2026-12-08, Codex ran the checks directly on the Ubuntu 26.04.1 LTS student VM (x86_64, VMware). A new `git clone --branch main --single-branch` from GitHub checked out `d7591cc`, the merge of [PR #17](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/17). The clone started clean with no `.venv` or `configs/.terraform`. Git 2.53.0, Terraform 1.14.7, and uv 0.13.10 were already available on the VM.

| Command | Exit | Observed result |
| --- | --- | --- |
| `terraform -chdir=configs init -backend=false -input=false -lockfile=readonly -no-color` | 0 | Downloaded and installed the signed AWS provider 6.75.0 from the existing lock file |
| `terraform -chdir=configs fmt -check -diff` | 0 | No formatting differences |
| `terraform -chdir=configs validate -no-color` | 0 | Configuration valid |
| `uv venv --python 3.12.16 .venv` | 0 | Fresh virtual environment using Python 3.12.16 |
| `uv pip install --python .venv/bin/python 'checkov==3.2.495'` | 0 | Fresh Checkov 3.2.495 install with a separate uv cache |

Repeated the Session 3B copy, edit, scan, and restore steps using `.venv/bin/checkov --directory "$scan_dir" --framework terraform --check CKV_AWS_53 --skip-download --output json`. The baseline, temporary violation, restored copy, and final `configs/` scan exited `0 → 1 → 0 → 0`. The JSON reported exactly one result in each scan for `CKV_AWS_53` on `aws_s3_bucket_public_access_block.lab` at `main.tf:5–12`, with zero skips and parse errors. Only the temporary violation failed. The restored copy matched the original byte for byte and the tracked checkout was clean. No AWS resources were deployed.

For hosted evidence from the preceding session, see the [required-check failure](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48063369785), the [corrected run](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48063577135), and the [passing PR #17 head](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48063816647).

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



## Session 6B — Presentation rehearsal

Codex ran the terminal demonstration on the student VM from the Session 6A clone. The compact scans showed one pass, the expected failure at exit 1, and one pass after the fix. Both GitHub run lookups returned the expected conclusions. Use this order for a short presentation.

| Show | Say |
| --- | --- |
| `configs/main.tf`, then the baseline scan | “Terraform describes an S3 bucket and its public-access settings. Checkov tests one requirement here. It expects public ACL blocking to be enabled.” |
| Change `block_public_acls` to `false` in a temporary copy | “The setting is valid Terraform syntax, but Checkov finds the policy violation. The output names `CKV_AWS_53`, the resource, and the file.” |
| Restore `true` and rerun the scan | “The same rule now passes. The configuration in the repository still passes.” |
| Open the [failed](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48063369785) and [corrected](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48063577135) runs on PR #17 | “GitHub Actions runs the same scan on pull requests. With the required-check rule active, GitHub reported `BLOCKED` on the failed revision and `CLEAN` after the fix.” |

Use the Session 3B temporary-copy commands from the repository root. For readable live output use `--compact` in place of `--output json`. To show the recorded CI conclusions from the terminal:

```sh
gh run view 48063369785 --json headSha,conclusion,url
gh run view 48063577135 --json headSha,conclusion,url
```

Close with the scope of the evidence. The lab verifies one static rule against one S3 resource and tests its required status on GitHub. The runs used Terraform files without deploying AWS resources. Custom Rego and Terraform plan evaluation remain optional extensions.

## Period 7 — OPA on Terraform plans

The Checkov job reads HCL and tests `block_public_acls`. The custom OPA job reads Terraform's plan JSON and requires all four public-access flags to be known `true` on the block associated with each planned S3 bucket. The input path is `configs/` → `terraform plan -out=lab.tfplan` → `terraform show -json lab.tfplan` → `data.lab.s3.decision`. The decision contains `valid_input`, `allow`, and `violations`. The Bash evaluator returns 0 only for an explicit, valid allow, 1 for a policy denial, and 2 for invalid input or evaluation failure.

### Session 7A — Rego and synthetic unit tests

[The policy](policy/s3.rego) expects a complete, non-errored Terraform plan in JSON format 1.x with at least one managed S3 bucket. It checks the planned resources in `resource_changes`, excludes pure deletes, and requires each bucket to have one matching public-access block. [The synthetic tests](policy/s3_test.rego) cover compliant input, each disabled flag, missing and unknown flags, missing or deleted blocks, wrong references, a second unprotected bucket, known target IDs, and invalid plans.

On 2026-12-08, the Ubuntu student VM ran OPA 1.11.0 with Rego v1. These commands exited 0 and all 12 tests passed.

```sh
opa fmt --fail --list policy
opa check --strict policy
opa test --fail-on-empty -v policy
```

### Session 7B — Terraform-generated plans

On the VM, Terraform 1.14.7 installed signed AWS provider 6.75.0 from the read-only lock file. The [test script](scripts/test-s3-plan.sh) copies the configuration into a disposable directory and adds an isolated provider configuration. It disables remote state initialization and resource refresh, clears inherited credentials and Terraform settings, sets dummy AWS identifiers, and routes AWS endpoints to loopback. Terraform contacts the registry to install the provider. It never runs `apply`. The script uses temporary override files for the negative plans and removes the binary and JSON plans when it exits.

In the baseline plan, `resource_changes[].change.after` contained the four boolean settings. The bucket's ID and the block's bucket target were in `after_unknown`. OPA used the exact `aws_s3_bucket.lab.id` reference from `configuration.root_module.resources` to associate them. A known target must also match the planned bucket ID. An unknown security flag is a denial, even when the bucket link is valid.

| Input to the evaluator | Exit | Observed result on the student VM |
| --- | --- | --- |
| Terraform-generated baseline | 0 | Explicit allow. The bucket ID and block target were unknown |
| Terraform-generated plan with `block_public_acls = false` | 1 | `aws_s3_bucket_public_access_block.lab.block_public_acls must be known true` |
| Terraform-generated plan with `block_public_acls = aws_s3_bucket.lab.id != ""` | 1 | Terraform marked the flag unknown and OPA returned the same finding |
| Valid JSON containing `{}` | 2 | Rejected as an invalid plan |
| Malformed JSON | 2 | OPA reported a parse error |

The test script exited 0 because each case returned its expected status and finding. For a trusted plan JSON you already have, run `bash scripts/evaluate-s3-plan.sh PATH_TO_PLAN_JSON`. Keep saved plans and their JSON private.

Scope: this is for the lab's root-module S3 resources without `count` or `for_each`. For unknown IDs it expects the simple direct bucket reference used in `configs/main.tf`. Terraform's JSON lists references but omits the full expression, so it cannot establish expression equivalence for arbitrary computed associations. This is an offline plan check for the lab, with no test of existing AWS infrastructure or runtime state.

### Session 7C — Run the policy in GitHub Actions

The `OPA S3 Terraform plan` job runs on pull requests with read-only repository access. It pins the Terraform setup action, Terraform 1.14.7, and the OPA 1.11.0 Linux AMD64 binary checksum. The job runs the Rego format, strict compilation, and unit tests before the real-plan suite. The baseline must allow. The other cases must reproduce their expected denials or errors. At the time of this demonstration, Checkov was the only required job.

In [PR #19](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/19), the deliberate revision `7c85dc2` set `ignore_public_acls = false` in a temporary checkout. The [hosted run](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48067868852) passed Checkov and the 12 Rego unit tests. The real baseline plan in the OPA job denied with `aws_s3_bucket_public_access_block.lab.ignore_public_acls must be known true`, and the job exited 1.

Restoring the setting in `ab6b47d` made [both hosted jobs pass](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48068057214). The OPA job logged 12 passing unit tests, then evaluator exits `0, 1, 1, 2, 2` for the five cases in the Session 7B table. The job passed because all outcomes matched. The corrected branch's Terraform files and provider lock matched `main`. No saved plans or state were committed, and no AWS resources were deployed.

#### Required checks and failure logs

On 2026-12-11, the [main ruleset](https://github.com/Kachilli6/automated_security_gate_policy_as_code/rules/29017605) was updated to require both jobs from the GitHub Actions app. The effective rules endpoint, `gh api repos/{owner}/{repo}/rules/branches/main`, returned both job names. `gh pr checks 21 --required` listed both jobs as passing.

On a pull request, open **Checks**, select **OPA S3 Terraform plan**, and expand **Test real Terraform plans and evaluation errors**. The [archived failed job](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48067868852/job/147482552127#step:6:1) shows the failing setting and exit code. The assistant verified the log through `gh api repos/{owner}/{repo}/actions/jobs/147482552127/logs`.

#### Repeat on the Ubuntu VM

From the repository root, use Terraform 1.14.7, Bash, and `jq`. If OPA is absent, download and verify the same binary as CI before adding it to the current terminal's `PATH`.

```sh
mkdir -p artifacts/tools
curl -fsSL https://github.com/open-policy-agent/opa/releases/download/v1.11.0/opa_linux_amd64_static -o artifacts/tools/opa &&
  printf '%s  %s\n' 53451e1d1362dbb11d6703c159b05de5cd18278fa4aee0b75a0b9590d573fd0a artifacts/tools/opa | sha256sum --check &&
  chmod +x artifacts/tools/opa &&
  export PATH="$PWD/artifacts/tools:$PATH"
```

```sh
opa version
opa fmt --fail --list policy
opa check --strict policy
opa test --fail-on-empty -v policy
TMPDIR="$PWD/artifacts" bash scripts/test-s3-plan.sh
```

Use the ignored workspace directory for the Terraform scratch files on this VM. See the [provider extraction troubleshooting entry](troubleshooting.md#aws-provider-extraction-exceeded-the-vms-temporary-filesystem-limit).

## S3 versioning extension

The Terraform example attaches an `aws_s3_bucket_versioning` resource to the lab bucket. OPA requires exactly one such resource per planned bucket and a known `versioning_configuration.status` of `Enabled`. The existing OPA pull-request job exercises the new rule through the same plan test script.

In the assistant environment, `terraform fmt -check -diff configs`, `terraform -chdir=configs validate -no-color`, and the existing Checkov `CKV_AWS_53` scan passed. OPA 1.11.0 passed formatting, strict compilation, and all 14 Rego tests.

Run the same offline suite using Terraform 1.14.7 and OPA 1.11.0 on `PATH`.

```sh
TMPDIR="$PWD/artifacts" bash scripts/test-s3-plan.sh
```

The assistant run used AWS provider 6.75.0 and exited 0. OPA allowed the baseline plan, denied the isolated `Suspended` plan with `aws_s3_bucket_versioning.lab.versioning_configuration.status must be known Enabled`, and allowed the restored plan. The original ACL and invalid-input cases also returned their expected results. The script uses dummy credentials and local AWS endpoints. No resources were deployed. This extension has yet to be reproduced on the student VM.

## Proposed Checkov versioning check

PR #21 adds `CKV_AWS_21` alongside `CKV_AWS_53` in the existing Checkov job. The job name remains unchanged to match the existing required status check. Verify the passing scan identifies the versioning resource and separately test a deliberate versioning violation; neither outcome is claimed here. No AWS deployment is needed.
