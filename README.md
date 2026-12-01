# runnerli-test

Acceptance suite for [runner.li](https://docs.runner.li)'s GitHub runners: the
GitHub counterpart of `test/ci-suite/` (Forgejo) and of the GitLab suite in
`aarno.aukia/runnerli-test`. Run it after a change to the GitHub path of the
launcher, the job environment or the sandbox, and before a GitHub claim goes
into docs.runner.li.

It is public on purpose: it shows what a job on runner.li can do, with the
same workflow syntax as on GitHub's runners.

## Setup

- The runner.li CI app is installed on this repository only; the pilot
  tenant `runnerli-test-gh` (codey-runner's `deploy/hosts/pilot/tenants.json`)
  serves the label `runnerli`, one job at a time.
- The suite runs only on `workflow_dispatch`. A push or a fork's pull
  request starts nothing.
- Packages on GHCR (`ghcr.io/runnerli-ci/runnerli-test/...`) hold what the jobs push.

## Run

```sh
./run.sh                 # on runner.li (label runnerli)
./run.sh ubuntu-latest   # the same suite on GitHub's runners, as a baseline
WORKFLOW=egress.yml ./run.sh runnerli untrusted   # what an untrusted ref can reach
```

`run.sh` starts the workflow, waits, and prints each job's conclusion and
duration with its `RESULT` and `INFO` lines. From the UI: Actions, suite,
"Run workflow".

The egress workflow runs on the branch `untrusted`, because main is a trusted
ref with open egress. Update the branch from main before a run:

```sh
git push origin origin/main:refs/heads/untrusted
```

## What each job expects

| Job | Expected |
| --- | --- |
| check-hello | runs; `INFO` kernel, CPUs, runner name |
| check-docker | build, Buildx build, push to GHCR with `GITHUB_TOKEN` |
| check-services | Postgres service answers by name from a container job |
| check-compose-and-networks | user networks resolve by name, egress works, Compose works |
| check-cache-write, check-cache-read | `actions/cache` carries over between jobs (GitHub's cache service) |
| check-artifacts-write, check-artifacts-read | artifacts pass between jobs |
| check-limits | survives; `INFO` CPUs, cgroup limits, disk, whether 4 GiB is refused |
| check-isolation | every `blocked-*` check passes; no service account token |
| check-multiarch | arm64 container runs under QEMU |
| check-toolchains | setup-node and setup-go work; setup-python is `INFO` |
| vshn-python-uv | setup-uv without the Actions cache, pytest |
| vshn-image-sbom-sign | build and push, SBOM, keyless cosign signature with GitHub's OIDC token |
| vshn-tool-cache | a downloaded tool cached in the tool cache with `actions/cache` |
| vshn-browser | headless Chrome from setup-chrome loads a page |
| release-version | full-history checkout with tags |
| release-build | matrix, QEMU and Buildx, linux/amd64 and linux/arm64 pushed to GHCR, `type=gha` cache |
| release-helm | Helm chart pushed to GHCR as OCI |
| egress-limits (egress.yml) | registries and GitHub reachable, every `blocked-*` check passes; with `ubuntu-latest` every one fails (the control) |
| egress-cache-*, egress-artifacts-* (egress.yml) | GitHub's cache and artifacts work on an untrusted ref |
| release-goreleaser | setup-go and goreleaser `--snapshot` for four targets |

`check-*` match the other forges' suites. `vshn-*` are the job types of our
own tenant, `release-*` those of an image-and-chart release workflow.
Jobs that need a customer's credentials (cloud deploys, agent API keys) are
left out.
