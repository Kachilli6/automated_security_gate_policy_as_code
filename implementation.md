# Implementation and results

## Current progress

Session 1A completed: the Ubuntu development environment,
installed tools, local repository and branches were inspected.

Session 1B in progress: Git identity was configured and a
dedicated documentation branch was created.

No executable Terraform configuration, security scan,
policy test or CI run has been implemented yet.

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

Commit, push and pull request: Pending.

Status: In progress.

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
