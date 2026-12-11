# Current project status

## Project and agreed milestone

DevSecOps Automated Security Gate & Policy-as-Code Lab, a university/portfolio project.
Repository: https://github.com/Kachilli6/automated_security_gate_policy_as_code
Use the seven periods in project.md for implementation sessions. The 12-week outline is retained only for academic documentation and should not guide scheduling or imply completed work.
Available study time: approximately 5–6 hours/week. Exact presentation date is not confirmed.

Core: one small S3 Terraform example, selected Checkov checks, local fail → fix → pass evidence, and GitHub Actions PR checks.
Verify required-check settings and blocked merging before claiming an enforced gate.
Period 7 (OPA/Rego and real plan evaluation) is optional for the first presentation. Cloud deployment is a separate decision.
S3 is the example infrastructure being checked, not a service hosted on the VM.

## Session plan and evidence

- Sessions 1A and 1B are complete. The Period 1 documentation merged in [PR #12](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/12).
- Session 2A added a single S3 bucket and attached all four Block Public Access settings.
- Session 2B passed Terraform initialization, formatting and validation in the assistant environment. The lock file pins AWS provider 6.75.0, and read-only initialization reused that version.
- Sessions 3A and 3B passed in the assistant environment. Checkov 3.2.495 reported pass → expected fail → pass for `CKV_AWS_53` on `aws_s3_bucket_public_access_block.lab`.
- Student-VM reproduction passed. Terraform 1.14.7 reused AWS provider 6.75.0. Checkov 3.2.495 confirmed the expected exit sequence `0 → 1 → 0` and a final pass on `configs/`. No AWS resources were deployed.
- Sessions 4A and 4B passed their demonstrations in GitHub Actions. The same PR showed a passing baseline, the expected failure, and a passing correction.
- Session 5A configured and verified the active ruleset on `main`. Session 5B verified GitHub reported a failing PR as blocked and the corrected PR as eligible to merge.
- Session 6A reproduced Terraform validation and the Checkov pass → expected fail → pass sequence on the student VM from fresh GitHub clone `d7591cc`. For Session 6B, Codex ran the terminal demo and recorded the presenter cues. The student can rehearse the spoken walkthrough from the notes.
- Session 7A passed 12 synthetic Rego tests. Session 7B verified real Terraform plan allow, denial, and invalid-input results on the student VM. Session 7C reproduced those results in GitHub Actions and verified an additional hosted OPA-only violation and its correction.

## Environment and unknowns

Student VM baseline verified in Session 1A:

- Ubuntu 26.04.1 LTS, x86_64.
- 2 vCPU, 3.3 GiB RAM, 3.8 GiB swap.
- 22 GiB available disk space.
- Git 2.53.0.
- System Python 3.14.4.
- uv 0.13.10.
- uv-managed Python 3.12.16.
- Terraform and Checkov not available in PATH.
- OPA and GitHub CLI not available in PATH.

The environment is sufficient for the initial lab.

Use uv to isolate Python dependencies from the system Python.

The Git repository uses HTTPS.
Git author identity is configured locally.
The Period 1 branch was pushed to GitHub. Session 6A verified Terraform 1.14.7 and Checkov 3.2.495 on the student VM.

Detailed environment evidence is recorded in implementation.md.

## Current and next session

Period 2 merged in [PR #13](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/13) at `eab9bcf`. Period 3 assistant-environment evidence merged in [PR #14](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/14) at `0d5d446`. The [student VM results](implementation.md#student-vm-reproduction--sessions-2b-3a-and-3b) are recorded separately.

Period 4 merged in [PR #15](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/15) at `b3ae17c`. The deliberate change at `3cdd82b` produced the [expected failure](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/47827925060), and `bebc074` restored the [passing configuration](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/47828106109).

The [main ruleset](https://github.com/Kachilli6/automated_security_gate_policy_as_code/rules/29017605) requires both `Checkov S3 public access` and `OPA S3 Terraform plan` from GitHub Actions and has an empty bypass list. GitHub reported both required checks passing on [PR #21](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/21). Session 5A documentation merged in [PR #16](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/16) at `4444192`.

Session 5B evidence merged in [PR #17](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/17) at `d7591cc`. GitHub returned `BLOCKED` for failing revision `21f59bc` and `CLEAN` after the correction at `66d6f2e`.

Session 6A evidence and the Session 6B presenter notes merged in [PR #18](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/18) at `b3f1827`.

Period 7 merged in [PR #19](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/19) at `73ffe78`. The [OPA-only violation](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48067868852) failed the OPA job while Checkov passed. The [corrected run](https://github.com/Kachilli6/automated_security_gate_policy_as_code/actions/runs/48068057214) passed both jobs.

The S3 versioning extension merged in [PR #20](https://github.com/Kachilli6/automated_security_gate_policy_as_code/pull/20) at `7ca321f`. Terraform validation, Checkov, all 14 Rego tests, and the offline plan demonstration passed in the assistant environment. Both jobs passed in GitHub Actions. See [commands and evidence](implementation.md#s3-versioning-extension).

Ruleset documentation is on `lab/require-opa-on-main` for review. No blocker. Next task: rehearse the offline versioning demonstration on the student VM and open the failed OPA step in GitHub Actions.

## How to resume in a new chat

Share the repository URL and ask the assistant to read AGENTS.md, STATUS.md, README.md, and relevant implementation/project notes. Ask it to inspect open PRs before choosing the next step.
If this handoff update is still on a PR branch, provide that PR link too.
Repository files cannot reveal uncommitted VM changes or commands never recorded. Supply those separately.
If the new chat cannot access GitHub, paste AGENTS.md and STATUS.md plus the relevant files/output.

## End-of-session handoff

Update this file, keeping it short:
- Completed task and commit/PR link; whether merged.
- Commands/tests actually run, where run, and outcomes (details in implementation.md).
- Current branch and local work not pushed, if known.
- Open blocker and the next single task.
- Any changed scope, time budget, or deadline.

Keep actual test evidence in implementation.md and reproduced bugs in troubleshooting.md. Do not mark planned work as complete.

## Checkov versioning proposal

PR #21 proposes adding CKV_AWS_21 to the existing required Checkov job. Hosted verification and a controlled negative versioning test remain to be confirmed. Next: inspect PR checks and test a deliberate violation before relying on the new coverage.
