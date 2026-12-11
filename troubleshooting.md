# Problems and fixes

## Terraform provider setup in the assistant sandbox

On 2026-12-07, `terraform init -backend=false` failed in the assistant sandbox because DNS access to the Terraform registry was blocked. After approval to run with registry access, the same command installed the signed provider and generated its lock file.

The sandboxed `terraform validate` then failed to load the provider schema. Terraform debug output showed that the AWS provider could not open its local Unix socket (`setsockopt: operation not permitted`). After approval to run with local socket access, the same validation command exited 0. Both retries succeeded in the assistant environment.

The versioning extension reproduced the provider startup failure in the assistant environment. Sandboxed validation reported `Unrecognized remote plugin message` with no provider stdout. The same validation passed outside the sandbox with the existing locked provider.

## Checkov installation in the assistant sandbox

On 2026-12-07, uv could not write to its default cache in the sandbox. Setting `UV_CACHE_DIR=/tmp/devsecops-uv-cache` let uv create the project virtual environment. The first `uv pip install` failed because sandbox DNS could not resolve PyPI. The same install with registry access exited 0, and `checkov --version` returned `3.2.495`.

During VM reproduction, the sandbox also blocked `gh pr list` from reaching GitHub and blocked `uv python list --only-installed` from writing its cache lock. GitHub's connector confirmed the PR state, `git fetch origin main` with network access confirmed the merge commit, and the same uv listing succeeded with `UV_CACHE_DIR=/tmp/devsecops-uv-cache`. The verification commands then ran directly on the VM.

## GitHub CLI rejected the JSON flag for PR checks

On 2026-12-08 in Session 5A, Ubuntu's GitHub CLI 2.46.0 returned `unknown flag: --json` for `gh pr checks 16 --required --json name,state,link`. The installed version's help listed `--required` and `--watch`. Running `gh pr checks 16 --required --watch --interval 10` displayed the required Checkov check, reported a pass, and exited 0.

## AWS provider extraction exceeded the VM's temporary filesystem limit

During the Session 7B probe, `terraform init` exited 1 with `disk quota exceeded` while extracting AWS provider 6.75.0. The VM's `/tmp` was a 1.7 GiB tmpfs with about 505 MiB free. The workspace was on a filesystem with 20 GiB available. A retry in the ignored workspace `artifacts/` directory installed the same signed provider and generated the plan. For the repeatable suite, use `mkdir -p artifacts` and `TMPDIR="$PWD/artifacts" bash scripts/test-s3-plan.sh`.

## Design corrections already identified

- Terraform generates plan JSON; OPA evaluates it. Plan JSON is not simply an HCL syntax tree.
- A failed workflow does not enforce merging without required-check settings.
- Deliberate violations belong outside the normal scan target.
- S3 default encryption and a custom requirement for SSE-KMS are different.
- The OPA command can evaluate a plan successfully and still return a policy denial. Read the decision and the evaluator's exit code.

These are design findings, not verified runtime fixes.

## Add an entry when a real problem occurs

### Short problem title

- Date / commit / environment:
- Command and error:
- Expected behavior:
- Root cause: unknown until verified
- Fix attempted:
- Verification command and actual result:
- Status: open or resolved

Do not mark a problem resolved until the original failing step has been rerun successfully.
