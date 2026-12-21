# End-to-End DevOps Lab — Living Runbook

**Started:** 2026-10-23
**Status:** In progress — Terraform/state/plan, Kubernetes health/storage/resource baseline, and targeted Git ignore-rule verification passed; final commit/staging review pending
**Maintainer:** Lab owner
**Environment:** Windows 11 Home 26H2, Docker Desktop host engine 29.9.2, Minikube v1.39.0, Kubernetes v1.36.1 (verified from user CLI output on 2026-12-21)
**Application:** Tutorial reference uses Python/Flask; actual application in this repository has not yet been independently verified. Do not assume .NET.
**Primary code/documentation platform:** GitHub
**Container registry:** Docker Hub
**Continuous integration/deployment:** GitHub Actions
**Additional platform:** GitLab, only when it serves a defined learning objective

> **Evidence rule:** Mark a step complete only after running it and recording the result. Do not infer that a component works merely because it has been installed.

## 1. Goal and target flow

Build, test, containerize, publish, deploy, and verify an application using a repeatable local DevOps delivery workflow. The referenced tutorial uses Flask; verify this repository’s application before selecting language-specific build steps.

```text
VS Code / application source code
          |
          v
Git commit and push -> GitHub repository
          |
          v
GitHub Actions CI -> restore -> build -> test -> Docker build/scan
          |
          v
Docker Hub (versioned container image)
          |
          v
GitHub Actions CD (self-hosted runner with local cluster access)
          |
          v
Minikube -> Kubernetes Deployment + Service -> health verification
          |
          v
Logs, metrics, rollback exercise, runbook and portfolio evidence

GitLab: optional comparison/mirror or separate CI exercise (avoid duplicating the main pipeline accidentally).
```

**Important distinction:** Docker Hub stores/publishes **container images**, not the primary project runbook. Commit and push this file, source, Dockerfile, Kubernetes YAML, and workflows to **GitHub** (or GitLab); push image artifacts to **Docker Hub**. The Docker Hub repository can link to the documentation.

## 2. Working rules

1. Work on a feature branch; use pull requests when appropriate. Never commit secrets, tokens, or a live `kubeconfig`.
2. Use image tags tied to a Git commit SHA or release version, not only `latest`.
3. Put configuration in environment variables, Kubernetes ConfigMaps, or Secrets as appropriate; never embed credentials in manifests or images.
4. Add build/test checks, health/readiness probes, resource requests/limits, least-privilege access, and rollback steps.
5. Favor small, verifiable changes. After every step, document **command → expected result → actual result → problem/fix → next step**.
6. Use a **self-hosted GitHub Actions runner** with appropriate local network access for deploying to a local Minikube cluster. A GitHub-hosted runner cannot normally reach a private laptop Minikube API server. Protect the runner and restrict which workflows can use it.
7. Never publish sensitive screenshots, credentials, local host keys, or private cluster configuration as portfolio evidence.

## 3. Project folder layout (target, not yet created)

```text
end-to-end-devops-lab/
├── src/                     # Application (tutorial: Python/Flask)
├── tests/                   # unit/integration tests, when available
├── Dockerfile
├── .dockerignore
├── .gitignore
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── (optional) configmap.yaml, namespace.yaml, ingress.yaml
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── cd.yml
├── docs/
│   ├── runbook.md           # living copy of this runbook
│   ├── architecture.md
│   └── troubleshooting.md
└── README.md
```

## 4. Milestone checklist

| Phase | Target | Status | Evidence to capture |
|---|---|---|---|
| 0 | Verify Terraform files/state safety, Git, Docker, kubectl, Minikube, and runtime | Targeted checks passed; final Git staging/commit review pending | Config audit + version/status outputs |
| 1 | Run .NET app and tests locally | Not started | URLs/logs/test results |
| 2 | Initialize/organize GitHub repository and branch strategy | Not started | Repo structure, clean commits |
| 3 | Create Dockerfile; build and test container locally | Not started | Local image, healthy container |
| 4 | Create namespace, Deployment, Service; deploy manually to Minikube | Not started | Pod readiness, service response |
| 5 | Add GitHub Actions CI (build/tests/image scan) | Not started | Passing CI run |
| 6 | Authenticate and publish immutable image tags to Docker Hub | Not started | Image digest and tag |
| 7 | Connect self-hosted runner to local Minikube for CD | Not started | Runner access validation |
| 8 | Automatically deploy a new image and verify rollout | Not started | Deployment revision, health test |
| 9 | Test failure/rollback, basic monitoring and security controls | Not started | Recovery and verification outputs |
| 10 | Finalize README, architecture, troubleshooting, runbook, and portfolio proof | Not started | Documentation PR/push |
| Optional | Add meaningful GitLab integration | Not started | Clear reason and demonstration |

## 5. Phase 0 — Confirm local tooling (NEXT)

Open **PowerShell in VS Code** and run:

```powershell
terraform version
terraform providers
git --version
docker version
kubectl version --client
minikube version
minikube status
```

**Pass conditions:** Terraform and Git are installed; Docker engine is accessible; kubectl and Minikube commands work; Minikube either reports a healthy cluster or gives an actionable reason it is not running. Check the application runtime when its language is confirmed.

**Recorded previous observation (not freshly validated):** In a December 14 Terraform session, `terraform init` installed `scott-the-programmer/minikube` v0.8.1 and `hashicorp/kubernetes` v3.6.0; `terraform validate` passed; a plan proposed one Minikube cluster named `devops-gitops`. This is historical evidence, NOT proof the files or cluster still match. A .NET SDK `10.0.402` was also reported, but the linked tutorial uses Flask.

**If `minikube status` shows Stopped:** record the output and confirm the Docker driver before starting it. Do not blindly recreate a cluster that might contain work.

## 6. Future execution steps (details completed when run)

### Phase 1 — Application
- Identify the actual application entry point and runtime. The linked tutorial uses Flask, while a prior draft assumed .NET.
- Run language-appropriate dependency installation, build/check, tests and local execution.
- Confirm which port/path is the health endpoint. Create one if missing.

### Phase 2 — Source control
- Create a GitHub repository and feature branch.
- Add `.gitignore`, README, and this runbook at `docs/runbook.md`.
- Record repository URL and commit SHA. Never push credentials.

### Phase 3 — Containerization
- Create a multi-stage `Dockerfile` appropriate for the app's .NET version.
- Add `.dockerignore`; build/tag the image; run it with the appropriate port mapping.
- Record Docker image ID/digest and successful local HTTP test.

### Phase 4 — Kubernetes
- Create namespace, Deployment and Service manifests (and ConfigMap/Secret only if required).
- Configure image, ports, resource requests/limits, readiness/liveness probes, and security context.
- Apply to Minikube; verify Pods, events, endpoints, and application response.

### Phase 5 — Continuous integration
- On PR/push: restore, build, test, optionally lint and scan dependencies/image.
- Fail CI if build/tests/scans violate the documented threshold.
- Require review/branch protection if supported.

### Phase 6 — Docker Hub publishing
- Create Docker Hub repository.
- Use Docker Hub access token stored as a GitHub Actions secret; do not print it.
- Publish an immutable tag (commit SHA/version) and record digest.
- Document image name and how to pull/test it.

### Phase 7 — Continuous deployment into local Minikube
- Install a **self-hosted runner** on a machine/network that can access the cluster.
- Confirm runner account can execute `kubectl config current-context` and `kubectl get nodes` safely.
- Ensure the intended deployment context is `minikube`; use least privilege rather than broadly exposing cluster credentials.
- Trigger CD on an approved event; deploy the versioned Docker Hub image.
- Validate `kubectl rollout status`, health checks, and rollback strategy.
- Do not expose the Minikube Kubernetes API to the public internet just to make GitHub-hosted CD work.

### Phase 8 — Operating and recovery checks
- Demonstrate log inspection, failed pod troubleshooting, successful re-deploy, and rollback.
- Add minimal metrics/dashboard if relevant to the learning goal.
- Capture sanitized evidence and write lessons learned.

### Optional — GitLab
- Choose a **defined** role: repository mirroring, a separate GitLab CI exercise, or artifact comparison.
- Document which service owns each trigger to avoid duplicate builds/deployments.

## 7. Command and troubleshooting log (append after every session)

### Session 001 — 2026-10-23 — Project kickoff
**Goal:** Define the end-to-end architecture and verify tool readiness.
**Done:** Initial runbook and target milestones drafted; persistent step-tracking requested.
**Not yet done:** No tool verification, cluster deployment, CI/CD pipeline, or Docker Hub push has been demonstrated in this session.
**Next action:** Run Phase 0 PowerShell checks above and capture their output.

### Session template (copy for each step)
**Date / Phase:**
**Goal:**
**Starting state:**
**Commands / files changed:**
```powershell
# Exact commands executed (remove tokens/secrets before sharing)
```
**Expected outcome:**
**Actual outcome / evidence:**
**Issue and root cause (if any):**
**Fix and verification:**
**Git branch / commit / PR:**
**Image tag / digest (if published):**
**Kubernetes namespace / context:**
**Next action:**

## 8. Completion definition

A portfolio-ready end-to-end result requires a reproducible source checkout; passing build/tests; Docker Hub image referenced by immutable tag; working Minikube Deployment/Service; GitHub Actions CI plus self-hosted CD; validated rollout and rollback; no committed secrets; and a concise, up-to-date `README.md`, diagram, and runbook in GitHub.

**Publishing cadence:** At each successful milestone, update the runbook, commit and push the documentation/code to GitHub, and publish to Docker Hub **when an image is built or changed**. Not every documentation edit requires a new image.


## 9. Session 002 — 2026-12-21 — Terraform configuration audit (IN PROGRESS)

**Reference video:** [Complete DevOps Project in 2026 — Terraform, Minikube, GitHub Actions, Helm, Argo CD](https://www.youtube.com/watch?v=HBRQJtqKh3U). Prior reconstruction based on video chapters is NOT an exact copy of the instructor's code.

**Repository observed previously:** `C:/Users/laura/devops-cicd-gitops-project/terraform`; Git branch `feature/terraform-minikube-setup`. Historical `terraform plan` suggested `1 to add, 0 to change, 0 to destroy` for a 1-node, Docker-driver cluster `devops-gitops` (2 CPUs, 4096 MB memory, 20 GB). These are past results, not current verified state.

**Core distinction:**
- `terraform { required_providers { minikube = { source = "scott-the-programmer/minikube" ... }; kubernetes = { source = "hashicorp/kubernetes" ... } } }` declares plugins.
- `provider "minikube" { ... }` configures the plugin that creates a local cluster.
- `provider "kubernetes" { ... }` configures Terraform's client for objects INSIDE the cluster; it can use host/certificate/key from `minikube_cluster.cluster`.
- They are complementary, not interchangeable. An instructor showing the Kubernetes provider does not imply the installed Minikube provider is wrong.

**Artifact audit checklist (file contents not yet inspected):**

| Artifact | What to inspect | Audit status |
|---|---|---|
| `provider.tf` | Required providers, provider blocks, and certificate references | **PASS — static audit 2026-12-21; connectivity not yet tested** |
| `main.tf` | `minikube_cluster.cluster` resource, Docker driver via variable, addons; resource allocations not explicit | **PASS — static structure; defaults now checked in `variables.tf`; actual runtime still unverified** |
| `backend.tf` | Local backend path/workspace; no real backend credential values in code | **PASS — local backend, path `terraform.tfstate`** |
| `variables.tf` | Cluster name, driver, Kubernetes version, variable types and defaults | **PASS — declarations/defaults; override and runtime checks pending** |
| `output.tf` or `outputs.tf` | Useful non-secret outputs, references exist; no export of keys/certificates | **PASS — static audit; runtime values pending** |
| `.gitignore` | Ignore `.terraform/`, state/backup, saved plans, secrets and override files; retain `.terraform.lock.hcl` | Awaiting actual file |
| Terraform state | Do not upload raw state; check `terraform state list`, `terraform workspace show`; absence before first `apply` can be normal | **PASS — resource address identified; live-state consistency pending** |
| Saved plan | Do not upload binary plan; run `terraform plan -no-color`, redact local/sensitive values, do not apply until reviewed | Awaiting local command results |
| Git tracking | Check if secret/state files were committed despite ignore rules; `git ls-files` and `git check-ignore` | **Tracked-file name scan PASS for specified patterns; ignore-rule matching remains** |

**Safe local checks (run inside the repository's `terraform` directory):**

```bash
pwd
ls -la
terraform fmt -check -recursive
terraform validate
terraform providers
terraform workspace show
terraform state list   # if initialized; failure with no state before apply is not automatically an issue
terraform plan -no-color  # review/redact locally before sharing; does not apply
git status --short
git ls-files | grep -E '(terraform\.tfstate|\.tfplan$|tfplan$|\.tfvars$)' || true
```

**Do not:** share raw `terraform.tfstate`, `.terraform/`, saved binary plans, client keys, Terraform provider credentials, or `terraform show -json` output; delete state; run `terraform apply`/`destroy` during an audit; create a second cluster manually with the same profile.

**Next:** Receive and line-by-line check the six editable text configuration files and Git ignore file against the project's intended behavior. Then record **pass / fix / why / evidence** for each. Only after this should the cluster be applied and validated with `kubectl get nodes`. Commit the sanitized runbook and Terraform source files to GitHub; publish an image to Docker Hub only when building or changing one.


### Checkpoint 2 — 2026-12-21 — Terraform CLI validation (PASS; deeper file audit pending)

**User-executed directory:** `~/devops-cicd-gitops-project/terraform` on branch `feature/terraform-minikube-setup`.

**Commands and observed results:**

| Command | Result | Interpretation |
|---|---|---|
| `terraform fmt -check` | No output/error shown | Formatting check appears to pass; confirm exit code if needed |
| `terraform validate` | `Success! The configuration is valid.` | Terraform syntax/schema/structural validation passed, not deployment assurance |
| `terraform providers` | Configuration requires `scott-the-programmer/minikube` v0.8.1 and `hashicorp/kubernetes` v3.6.0 | Both required provider dependencies are recognized |
| `terraform providers` (state section) | State requires only `scott-the-programmer/minikube` | The current Terraform state references Minikube-managed resources only; it does not prove cluster health or indicate a missing Kubernetes provider |

**No changes made.** Provider requirements alone do not reveal whether `provider "kubernetes"` is configured with the right connection values. `terraform validate` does not prove reachability of the Kubernetes API, correct state backend, or a clean plan.

**Next safe verification:** inspect actual `provider.tf` and `main.tf`; review `terraform state list` for names/types (do not share `terraform state show` or raw state); then audit `backend.tf`, `variables.tf`, `outputs.tf`, `.gitignore` and `terraform plan` without `apply`. Do not upload state or binary plan.


### Checkpoint 3 — 2026-12-21 — `provider.tf` static audit (PASS)

**Source reviewed:** Text pasted by the project owner, in `terraform/provider.tf`.

- Terraform constraint `required_version = ">= 1.5.0"`: syntactically valid; note it is a lower bound, not an exact CLI version pin.
- `required_providers.minikube`: `scott-the-programmer/minikube`, version `0.8.1`: present and matches previous `terraform providers` result.
- `required_providers.kubernetes`: `hashicorp/kubernetes`, version `3.6.0`: present and matches previous `terraform providers` result.
- `provider "minikube"` reads `var.kubernetes_version`: valid reference if `variables.tf` declares the intended value. (Terraform validation already passed; runtime selection remains unverified.)
- `provider "kubernetes"`: `host`, `client_certificate`, `client_key`, and `cluster_ca_certificate` reference `minikube_cluster.cluster`. This pattern is directly documented in the Minikube provider's upstream README; all field names match.
- **Result:** No modification recommended now. Static validation does not verify cluster health, certificate freshness, host reachability or actual workload deployment.
- **Architecture caution:** Using a Kubernetes provider that relies on a cluster created in the same root module can introduce bootstrap/plan-time issues for some Kubernetes resources. Keep cluster provisioning separate from app rollout through Helm/Argo CD, and avoid dual Terraform/GitOps ownership of identical Kubernetes objects.
- **Security:** Client keys and certificates can reside in Terraform state. Do not commit/share state, saved binary plans or raw secrets. Keep `.terraform.lock.hcl` under version control and preserve `.gitignore` rules.
- **Upstream reference:** https://github.com/scott-the-programmer/terraform-provider-minikube/blob/main/README.md (see provider example and outputs).

**Next:** Review the content of `main.tf` against `minikube_cluster.cluster`, cluster name, Docker driver, hardware settings, and addon selection before checking variables/backend/outputs/ignore. No `apply` or `destroy` during the static audit.


### Checkpoint 4 — 2026-12-21 — `main.tf` static audit (STRUCTURAL PASS; values pending)

**Source:** Project owner's pasted `terraform/main.tf`:

```hcl
resource "minikube_cluster" "cluster" {
  cluster_name = var.cluster_name
  driver       = var.driver
  addons = [
    "default-storageclass",
    "storage-provisioner"
  ]
}
```

**Findings:**
- Correct resource type and local label `minikube_cluster.cluster`, which matches references in `provider.tf`.
- `cluster_name = var.cluster_name` and `driver = var.driver` are valid variable references; final values require checking `variables.tf` and any effective `.tfvars`/environment overrides. No assertion that the Docker driver is currently selected until these are checked.
- `default-storageclass` and `storage-provisioner` are documented Minikube addons that support default dynamic persistent-volume provisioning. They do not install Helm or Argo CD.
- No explicit `nodes`, `cpus`, `memory`, or `disk_size` here. A single node is the provider's default; CPU/RAM/disk values are determined by Minikube/provider defaults or external settings, and should not be reported as explicitly configured in this file. For reproducible labs, consider pinning these later, **after** assessing host capacity and confirming that a plan would not replace an existing cluster. The provider schema takes `cpus` and `memory` as strings.
- Kubernetes version is configured in the provider through `var.kubernetes_version`; do not duplicate it in `main.tf` without a reason.
- **Disposition:** No edit yet; structure passes. Capacity, selected driver, effective version, Terraform state drift, and runtime health remain unverified.

**Next safe check:** Read `variables.tf` (reviewed below). Then continue `backend.tf`, `outputs.tf`, `.gitignore`, state resource names, and plan review before any infrastructure changes.

**Reference:** https://registry.terraform.io/providers/scott-the-programmer/minikube/0.8.1/docs/resources/cluster


### Checkpoint 5 — 2026-12-21 — `variables.tf` static audit (PASS; effective runtime pending)

**Source:** Project owner's pasted `terraform/variables.tf`:

```hcl
variable "cluster_name" {
  description = "Name of the Minikube cluster"
  type        = string
  default     = "devops-gitops"
}

variable "driver" {
  description = "Driver used to run Minikube"
  type        = string
  default     = "docker"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the Minikube cluster"
  type        = string
  default     = "v1.36.1"
}
```

**Findings:**
- PASS: All three declarations use `string`, include descriptions, and correspond exactly to the references in `main.tf` and `provider.tf`.
- PASS: `cluster_name = "devops-gitops"` defines a consistent intended local Minikube profile; check existing state/profile before launching or replacing anything.
- PASS: `driver = "docker"` is appropriate for local Windows + Docker Desktop, conditional on Docker Engine readiness. Docker driver does not imply Kubernetes itself uses Docker as its internal container runtime.
- PASS, compatibility in principle: `kubernetes_version = "v1.36.1"` is an actual Kubernetes version, and Minikube v1.39.0 explicitly added Kubernetes v1.36 support. Confirm installed Minikube CLI and actual running cluster version before treating it as deployed.
- FOLLOW-UP: Version `v1.36.1` is an older patch; Kubernetes lists `v1.36.8` (2026-12-08) as a later patch release. Consider an intentional patch update for ongoing lab security/reproducibility, but do **not** change it until `terraform plan` and state/cluster impact have been reviewed; a version change may cause replacement or recreation.
- FOLLOW-UP: Defaults are not proof of **effective** values; a command-line `-var`, `terraform.tfvars`, `*.auto.tfvars`, environment `TF_VAR_*`, or module input may override them. Check locally without disclosing sensitive content.
- NOT CONFIGURED: No `cpus`/`memory` variables and no explicit resource allocations in `main.tf`. This is optional for initial learning but should be evaluated for the Helm/Argo CD stage and possible resource recreation.

**Decision:** Keep the three variables unchanged for now. Do not run `apply`, `destroy`, manually recreate the cluster, or upload raw Terraform state/plan.

**Next:** `cat backend.tf`, then `cat outputs.tf`, inspect `.gitignore` from the project root, finally perform safe `terraform state list` and redacted plan review.

**References:** https://github.com/kubernetes/minikube/blob/master/CHANGELOG.md (v1.39.0); https://kubernetes.io/releases/ ; https://registry.terraform.io/providers/scott-the-programmer/minikube/0.8.1/docs/resources/cluster .

### Checkpoint 6 — 2026-12-21 — `backend.tf` static audit (PASS for single-user local lab; safety review pending)

**Source:** Project owner's pasted `terraform/backend.tf`:

```hcl
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
```

**Findings and decision:**
- PASS: `backend "local"` and `path` are valid. Terraform writes state to `terraform/terraform.tfstate` for the default workspace when executing from this Terraform root; the explicitly configured `terraform.tfstate` path matches the local backend default.
- PASS for a **single-user local Minikube exercise**: no AWS S3/HCP Terraform backend is required. The local backend uses OS-level state locking; it is **not** a shared/team remote state solution.
- SECURITY GATE: Terraform state and backups may include sensitive fields, including Kubernetes credentials derived from Minikube. Never commit, upload or paste raw `terraform.tfstate`, `terraform.tfstate.backup`, or saved binary `*.tfplan`/`tfplan` files. Preserve state; deleting it does not safely remove the cluster.
- REPRODUCIBILITY GATE: Confirm the repository root `.gitignore` excludes Terraform state, temporary working directories, and saved plans; confirm they are **not already tracked** (`git ls-files 'terraform/*.tfstate*' 'terraform/*.tfplan' 'terraform/tfplan'`). `.gitignore` alone does not untrack committed files.
- COMMIT: Version-control `backend.tf` and `.terraform.lock.hcl` along with the other non-sensitive configuration. Do **not** ignore `.terraform.lock.hcl`.
- FOLLOW-UP: Protect and back up the local state privately if it must survive workstation loss. For team/remote use, deliberately migrate to a remote backend with access controls and appropriate locking. Do not change backend or run `terraform init -migrate-state` casually.
- **No config edits recommended at this checkpoint.** Runtime state contents and current workspace not inspected.

**Next safe review:** `cat outputs.tf` from `terraform/`; afterward inspect root `.gitignore` and Git tracking before `terraform state list` and a read-only, reviewed `terraform plan`.

**References:** https://developer.hashicorp.com/terraform/language/backend/local ; https://developer.hashicorp.com/terraform/language/style ; https://developer.hashicorp.com/terraform/language/manage-sensitive-data


### Checkpoint 7 — 2026-12-21 — `outputs.tf` static audit (PASS; runtime values pending)

**Source:** Project owner's pasted `terraform/outputs.tf`:

```hcl
output "cluster_name" {
  description = "Name of the provisioned cluster"
  value       = minikube_cluster.cluster.cluster_name
}

output "kubernetes_host" {
  description = "Kubernetes API server endpoint"
  value       = minikube_cluster.cluster.host
}
```

**Findings and decision:**
- **PASS:** Both output blocks use valid Terraform syntax and include useful descriptions.
- **PASS:** Both expressions reference `minikube_cluster.cluster`, which is the resource declared in `main.tf`. The owner's earlier `terraform validate` succeeded; this is a static structural check.
- **PASS:** Only cluster name and API endpoint are exposed; no certificate or private key is output. The endpoint itself is not an authentication secret, but it is local infrastructure metadata and should be shared thoughtfully.
- **FOLLOW-UP:** Outputs are computed/stored during apply. `terraform output` reads values **already saved in state**; if no successful apply was performed, outputs may be absent or stale. Do not claim an active/healthy cluster from these definitions alone.
- **SECURITY:** Even `sensitive = true` would not remove values from state; do not introduce certificate/client-key outputs. Do not paste raw state or `terraform output -json` indiscriminately.
- **Decision:** Keep `outputs.tf` unchanged. The current audit is **5/5 Terraform configuration files reviewed statically**; `.gitignore`, state integrity, effective overrides, and plan remain to be verified.

**Next safe command (while in `terraform/`):**

```bash
cat ../.gitignore
```

If `.gitignore` is missing at the repository root, inspect `ls -la ..` before creating a new file. After its contents are reviewed, check Git tracking and state **names only**, then a sanitized plan. Avoid `terraform apply` until then.

**References:** https://developer.hashicorp.com/terraform/language/values/outputs ; https://developer.hashicorp.com/terraform/cli/commands/output ; https://developer.hashicorp.com/terraform/language/manage-sensitive-data


### Checkpoint 8 — 2026-12-21 — Root `.gitignore` review (STATIC PASS; tracked-sensitive-file name scan PASS, remaining checks pending)

**Source:** Project owner pasted `devops-cicd-gitops-project/.gitignore`:

```gitignore
# Terraform working directories
**/.terraform/*

# Terraform state
*.tfstate
*.tfstate.*

# Terraform variable files
*.tfvars
*.tfvars.json

# Terraform plans
*.tfplan
tfplan

# Crash logs
crash.log
crash.*.log

# Sensitive files
.env
*.pem
*.key
kubeconfig

# Python
__pycache__/
*.pyc
.venv/
venv/

# IDE
.vscode/
.idea/
```

**Review:**
- **PASS (static):** Terraform `.terraform` working files, state and backup files, `*.tfvars` and `*.tfvars.json`, binary plan files named `*.tfplan` or `tfplan`, crash logs, environment files and selected private keys are excluded from future tracking. Python caches and IDE settings are excluded.
- **PASS (static):** `.terraform.lock.hcl` is *not* ignored, which is intentional: keep Terraform provider dependency lock files in Git for reproducibility.
- **PASS (observed 2026-12-21):** From `~/devops-cicd-gitops-project/terraform`, `git ls-files -- .terraform.lock.hcl` returned `.terraform.lock.hcl`. This confirms that the Terraform dependency lockfile is tracked in Git’s index. It does not establish whether sensitive files elsewhere in the repository are tracked.
- **NOT YET PROVED:** Ignore rules do not untrack items already present in the Git index/history. We must check `git ls-files` and whether these rules really match intended paths. If state or secrets were committed before, further history and credential-exposure remediation may be needed.
- **OPTIONAL CLEANUP:** `**/.terraform/` is a simpler directory pattern for future edits; existing `**/.terraform/*` is serviceable. Other saved binary plan filenames (for example, `plan.out`) are not covered; use standard `cluster.tfplan` naming or add a matching rule if needed. `.tfvars.example` templates can be checked in if they contain no secrets.
- **SECURITY:** Local state and saved binary Terraform plans can contain certificate/key material. Never paste raw `.tfstate`, private keys, or full binary plans into the chat, and never use `git add -f` to override ignore rules for those files.

**Next safe commands — in `devops-cicd-gitops-project/terraform`:**

```bash
# Verify rules independently of whether a file already exists or is tracked:
git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env

# Scan tracked files across the ENTIRE repository (not just terraform/):
git -C .. ls-files | grep -Ei '(\.tfstate(\.|$)|\.tfplan$|(^|/)tfplan$|\.tfvars(\.json)?$|\.pem$|\.key$|(^|/)\.env$|(^|/)kubeconfig$)' || true

# Dependency lock file is intentionally eligible for tracking:
git ls-files -- .terraform.lock.hcl
# Observed output: .terraform.lock.hcl (PASS — tracked)
```

**Expected:** `git check-ignore -v` names a matching root `.gitignore` rule for every sample; the tracked-sensitive-file search produces no results; the lockfile is tracked or ready to commit. If anything sensitive appears in the tracked-file search, pause before pushing and diagnose it. Next inspect `terraform state list` (resource addresses only), outputs and a refreshed plan without applying changes.

**Reference documentation:** https://git-scm.com/docs/git-check-ignore ; https://git-scm.com/docs/git-ls-files ; https://developer.hashicorp.com/terraform/language/files/dependency-lock ; https://developer.hashicorp.com/terraform/language/manage-sensitive-data


### Checkpoint 9 — 2026-12-21 — Git index scan (PASS for checked filename patterns)

**User-observed commands:**

```bash
git ls-files -- .terraform.lock.hcl
# .terraform.lock.hcl
git -C .. ls-files | grep -Ei '(\.tfstate|\.tfplan$|tfplan$|\.tfvars|\.pem$|\.key$|\.env$|kubeconfig$)' || true
# no matching paths printed
```

- **PASS:** `.terraform.lock.hcl` is tracked, as intended.
- **PASS within scope:** Git's current index contains no paths matching the regular expression in the second command. This is not a historical secret-exposure audit and does not rule out other sensitive filenames.
- **CLI learning:** A `$` preceding a command in examples represents the shell prompt; do not paste `$` or preceding example output as a command. An accidental paste produced `bash: $: command not found` and `bash: .terraform.lock.hcl: command not found`; this did not change Git or Terraform files.
- **Outstanding:** Test ignore-rule matching with `git check-ignore -v --no-index ...`; review `terraform state list` (resource addresses only), `terraform workspace show`, a read-only plan, and actual Minikube health. Do **not** post raw state, secret fields, or saved plans.

**Next single action:** From `~/devops-cicd-gitops-project/terraform`, run `terraform state list`. This does not mutate infrastructure and prints Terraform resource addresses, not raw state.


### Checkpoint 10 — 2026-12-21 — Terraform state resource listing (PASS for resource identity)

**User-observed command (run twice with identical results):**

```bash
terraform state list
# minikube_cluster.cluster
```

- **PASS:** The active Terraform backend/state records the resource address `minikube_cluster.cluster`, which matches `resource "minikube_cluster" "cluster"` in `main.tf`. The repeated result is consistent.
- **Not proven:** Whether the Minikube cluster still exists, is running, uses the expected Kubernetes version, has a ready node, or has drifted from Terraform configuration. The state listing only prints resource addresses; it does not contact the Kubernetes API or check Minikube status.
- **Security:** Do not paste or publish raw Terraform state, `terraform state show`, `terraform show -json`, or saved binary plans. They may include certificate/key information.
- **Next:** Run a non-applying Terraform plan for drift/change detection; record only the summary/exit code and any non-sensitive proposed actions. Verify live cluster afterwards with `minikube status -p devops-gitops` and `kubectl --context devops-gitops get nodes`.

**Next command, from `terraform/` (Git Bash):**

```bash
terraform plan -detailed-exitcode -no-color
echo "Plan exit code: $?"
```

Interpret exit code `0` as no proposed changes, `2` as changes proposed (review the actions; do not apply yet), and `1` as an error requiring investigation. The plan itself does not deploy or destroy resources. If the output includes sensitive values, redact them before sharing.

**Outstanding security check:** `git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env` (not yet observed).

### Checkpoint 11 — 2026-12-21 — Terraform refresh/plan (PASS: no changes)

**Observed, from `~/devops-cicd-gitops-project/terraform` on branch `feature/terraform-minikube-setup`:**

```bash
terraform plan -detailed-exitcode -no-color
# minikube_cluster.cluster: Refreshing state... [id=devops-gitops]
# No changes. Your infrastructure matches the configuration.
echo "Plan exit code: $?"
# Plan exit code: 0
```

**Assessment:** PASS. Terraform refreshed `minikube_cluster.cluster` with ID `devops-gitops` and proposed **0 additions, 0 changes, 0 destroys**. Exit code 0 confirms no pending changes for this Terraform configuration at plan time. No `terraform apply` is needed now. This establishes the state/configuration/provider read comparison, **not** whether the Kubernetes API is responsive or Pods and nodes are healthy. Do not change any Terraform files solely to make them look identical to the video.

**Next runtime verification (one step at a time):**

```bash
minikube status -p devops-gitops
# Then, after reviewing status:
kubectl config get-contexts
kubectl --context devops-gitops get nodes -o wide
kubectl --context devops-gitops get pods -A
```

Expect Minikube status entries such as `host: Running`, `kubelet: Running`, and `apiserver: Running`, plus at least one `Ready` node. The profile-specific `kubectl` context must exist before using it; if not, diagnose rather than changing the active context blindly. Review core system Pods and resource capacity before planning Argo CD. Later verify `.gitignore` rules with `git check-ignore -v --no-index ...` (pending; tracked-sensitive-files scan already passed for its patterns).

**Status:** Terraform static audit, state resource listing and Terraform no-change plan complete; live cluster validation pending. Treat this checkpoint as verified from the user-provided CLI output, not as independent execution by the assistant.

### Checkpoint 12 — 2026-12-21 — Minikube runtime status (STOPPED; operational recovery required)

**Observed (twice, from `terraform/`):**

```text
$ minikube status -p devops-gitops
devops-gitops
type: Control Plane
host: Stopped
kubelet: Stopped
apiserver: Stopped
kubeconfig: Stopped
```

**Diagnosis:** The Terraform code/state comparison was clean (`terraform plan -detailed-exitcode` returned 0), but the Minikube profile's runtime is stopped. These are different checks: a no-change Terraform plan does **not** prove the Kubernetes control plane is live. This does **not** on its own mean provider, backend, plan, or state is corrupt. The specific cause of stopping has not yet been established; shutting down Docker Desktop/Windows or intentionally stopping Minikube are possible reasons, not verified causes.

**Safe recovery, preserving existing Terraform-managed Minikube profile:**

1. Start Docker Desktop and confirm its Linux container engine is running. In Git Bash run `docker info --format '{{.ServerVersion}}'`. Do not continue if Docker returns a connection error; troubleshoot Docker first.
2. Resume the **existing** cluster: `minikube start -p devops-gitops`. Omit explicit driver, version, and resource flags here to avoid accidentally changing profile settings. Starting an existing stopped profile is an operational action, not running `terraform apply` or creating a different profile. If it reports a mismatch or other error, stop and inspect the message before retrying with additional flags.
3. Verify `minikube status -p devops-gitops`, `kubectl config get-contexts`, `kubectl --context devops-gitops get nodes -o wide`, and `kubectl --context devops-gitops get pods -A` when the appropriate context exists. Expect `host`, `kubelet`, and `apiserver` to be running and at least one node `Ready`.
4. After successful recovery, optionally run another `terraform plan -detailed-exitcode -no-color` and review its exit code to ensure no unintended Terraform changes arose. Do not run `terraform apply`, `minikube delete`, `terraform destroy`, or delete state as troubleshooting shortcuts.

**Status:** Cluster runtime verification **BLOCKED (stopped)**; cause and restart outcomes pending. The earlier Terraform plan PASS remains valid for the plan's scope. Avoid claiming Kubernetes runtime health until confirmed.

**Reference:** https://minikube.sigs.k8s.io/docs/commands/status/ ; https://minikube.sigs.k8s.io/docs/commands/start/ ; https://minikube.sigs.k8s.io/docs/drivers/docker/

### Checkpoint 13 — 2026-12-21 — Docker engine verified; existing Minikube profile restarted

**Observed (Git Bash, `terraform/`, branch `feature/terraform-minikube-setup`):**

```text
$ docker info --format '{{.ServerVersion}}'
29.9.2

$ minikube start -p devops-gitops
[devops-gitops] minikube v1.39.0 on Microsoft Windows 11 Home 26H2
Using the docker driver based on existing profile
Restarting existing docker container for "devops-gitops"
Preparing Kubernetes v1.36.1 on Docker 29.7.2
Verifying Kubernetes components...
Enabled addons: storage-provisioner, default-storageclass
Done! kubectl is now configured to use "devops-gitops" cluster and "default" namespace by default
```

**Assessment:** Docker host engine responded (`29.9.2`); Minikube successfully restarted the **existing** `devops-gitops` profile using Docker (no `terraform apply`, state deletion, or cluster recreation). The Kubernetes version shown is `v1.36.1`, matching `variables.tf`; both declared storage addons were enabled. The Docker `29.7.2` shown during node preparation is a different context from the Docker Desktop engine output; do not assume this is a version conflict without other evidence. Minikube advertised `1.37.0` as an optional Kubernetes upgrade; **do not upgrade** as part of this recovery. Terraform's earlier zero-change plan remains a separate configuration/state checkpoint.

**Next runtime validation (read-only commands):**

```bash
minikube status -p devops-gitops
kubectl --context devops-gitops get nodes -o wide
kubectl --context devops-gitops get pods -A
```

Pass criteria: `host`, `kubelet` and `apiserver` all Running, a `Ready` node, and core system Pods healthy (some may briefly be starting). Capture actual output before marking runtime PASS. Then optionally rerun a Terraform no-change plan; review proposed changes before any apply. **Still pending:** `.gitignore` rule test using `git check-ignore -v --no-index` and a final repository documentation commit/push. Do not push state, plans, credentials, or secrets; publish built images to Docker Hub only when the image pipeline is ready.

### Checkpoint 14 — 2026-12-21 — Kubernetes control plane, node, and system Pods healthy (PASS)

**Evidence:** Commands run in Git Bash from `~/devops-cicd-gitops-project/terraform` on `feature/terraform-minikube-setup` after restarting the existing Minikube profile.

```bash
minikube status -p devops-gitops
# host: Running
# kubelet: Running
# apiserver: Running
# kubeconfig: Configured

kubectl --context devops-gitops get nodes -o wide
# NAME            STATUS  ROLES           AGE  VERSION   INTERNAL-IP
# devops-gitops   Ready   control-plane   7d   v1.36.1   192.168.58.2

kubectl --context devops-gitops get pods -A
# kube-system: coredns, etcd, kube-apiserver, kube-controller-manager,
# kube-proxy, kube-scheduler, storage-provisioner all 1/1 Running
```

**Assessment:** PASS for runtime health at time of check. The single node is `Ready` and all seven listed system Pods are `1/1 Running`; kubelet, host, and API server report Running. Pods show recent restarts following cluster restart (mostly 1; storage provisioner 3 total), but all are healthy now; watch for *continuously increasing* restarts rather than treating a nonzero historical count alone as failure. Node age 7 days corroborates that the existing cluster was resumed rather than newly provisioned. `EXTERNAL-IP <none>` is expected for a local Minikube node. Docker Desktop engine `29.9.2` and node-reported runtime `docker://29.7.2` are observations from different environments; no error inferred.

**Remaining pre-deployment checks (read only):**

```bash
kubectl --context devops-gitops get storageclass
kubectl --context devops-gitops get node devops-gitops -o jsonpath='{.status.allocatable.cpu}{" CPU, "}{.status.allocatable.memory}{" memory\n"}'
```

The storage class check should show a default class (often `standard`), not just the presence of an enabled addon. The allocatable command helps assess available schedulable capacity for application and later Argo CD; values are *allocatable capacity*, not live free usage. If the Git ignore-rule test has not yet been run, do it before pushing any repository updates:

```bash
git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env
```

Optional final drift recheck after restart: `terraform plan -detailed-exitcode -no-color` followed immediately by `echo "Plan exit code: $?"`; do not apply changes without review. Next project phase after these checks: review app scaffold/tests and containerize the app, then CI/push to Docker Hub, Helm manifests, Argo CD GitOps. Record source commits in GitHub; Docker Hub stores images, not runbook files.


### Checkpoint 15 — 2026-12-21 — Default Kubernetes StorageClass (PASS for configuration/existence)

**Observed:** From Git Bash in `~/devops-cicd-gitops-project/terraform`, the command below was run twice with the same result:

```bash
kubectl --context devops-gitops get storageclass
# NAME                 PROVISIONER                RECLAIMPOLICY   VOLUMEBINDINGMODE   ALLOWVOLUMEEXPANSION   AGE
# standard (default)   k8s.io/minikube-hostpath   Delete          Immediate           false                  7d
```

**Assessment:** PASS — the existing cluster has a default StorageClass named `standard` serviced by the built-in `k8s.io/minikube-hostpath` provisioner; this is consistent with the `default-storageclass` and `storage-provisioner` addons in `main.tf` and previously healthy `storage-provisioner` Pod. The class existed for seven days at observation time. This **does not yet prove** a test PersistentVolumeClaim successfully provisions and binds; that can be smoke-tested later if the app needs persistent storage.

**Fields explained / operational caution:**

- `Delete`: dynamically provisioned PV storage is normally deleted when its claim is deleted; **do not use for irreplaceable data without backups**.
- `Immediate`: attempts volume binding/provisioning when a PVC is created, before waiting for a consuming Pod.
- `false`: the StorageClass does not permit PVC volume expansion through `allowVolumeExpansion`.
- Minikube hostPath is a local, development-oriented provisioner; not a production highly available storage platform.

**Next (read-only cluster resource capacity):**

```bash
kubectl --context devops-gitops get nodes -o custom-columns=NAME:.metadata.name,CPU_ALLOCATABLE:.status.allocatable.cpu,MEMORY_ALLOCATABLE:.status.allocatable.memory
```

Record output and assess whether Minikube has adequate resources for the app, Helm and Argo CD. **Allocatable is schedulable capacity, not live free resources.** For actual utilization, cluster metrics tooling would be needed. Verify final ignore-rule matches before pushing:

```bash
git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env
```

Do not run `terraform apply` or change the storage policy as a reaction to the successful storageclass listing. Once all preflight checks pass, update/commit the runbook and project configuration to GitHub; push container images (not runbook files) to Docker Hub at the image-publishing milestone.

### Checkpoint 16 — 2026-12-21 — Kubernetes node allocatable CPU/memory (PASS for reported capacity; actual limits and usage pending)

**Evidence — Git Bash, project `~/devops-cicd-gitops-project/terraform`, branch `feature/terraform-minikube-setup`:**

```bash
kubectl --context devops-gitops get nodes -o custom-columns=NAME:.metadata.name,CPU_ALLOCATABLE:.status.allocatable.cpu,MEMORY_ALLOCATABLE:.status.allocatable.memory
# NAME            CPU_ALLOCATABLE   MEMORY_ALLOCATABLE
# devops-gitops   16                16007244Ki
```

**Assessment:** Kubernetes reports 16 allocatable logical CPUs and 16,007,244 KiB (about 15.27 GiB) of allocatable memory for its single `Ready` node. These are *scheduler-advertised capacity*, **not live free memory/CPU**, guaranteed Docker limits, or evidence of application resource sufficiency under load. Earlier `main.tf` contains no explicit `cpus` or `memory` attributes; do **not** label this cluster as explicitly provisioned with 2 CPU / 4 GiB. Reported capacity is unexpectedly higher than the tutorial's suggested sizing; Docker Desktop/WSL2 and Minikube container settings may explain this, and should be verified rather than guessed.

**Next read-only diagnostic (check Minikube Docker container configuration):**

```bash
docker inspect devops-gitops --format 'NanoCPUs={{.HostConfig.NanoCpus}} MemoryBytes={{.HostConfig.Memory}}'
```

If this reports zero values, they generally indicate no explicit limits in those Docker HostConfig fields, not zero resources. If inspect cannot find the container, find its name with `docker ps -a --format '{{.Names}}'` and use the existing Minikube node container. Cross-check the reported limits against Kubernetes and Docker Desktop/WSL2 settings before modifying Terraform or Minikube. Later, `kubectl describe node devops-gitops` provides summed requested/limit reservations. `kubectl top node devops-gitops` shows usage only when Metrics Server is configured; do not enable addons without reviewing the change. Keep current cluster intact; no Terraform apply/destroy necessary on the evidence so far.

**Security follow-up:** `git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env` has been requested but not yet shown. Confirm ignore rules before Git push. Documentation belongs in GitHub/GitLab; application images belong in Docker Hub.

### Checkpoint 17 — 2026-12-21 — Docker limits of Minikube node (PASS for configured container limits; capacity discrepancy under review)

**Evidence (read-only), Git Bash in `~/devops-cicd-gitops-project/terraform`, branch `feature/terraform-minikube-setup`:**

```bash
docker inspect devops-gitops --format 'NanoCPUs={{.HostConfig.NanoCpus}} MemoryBytes={{.HostConfig.Memory}}'
# NanoCPUs=2000000000 MemoryBytes=4294967296
```

**Interpretation:** The existing Minikube Docker container is configured with a **2-CPU quota** (`2,000,000,000` NanoCPUs) and a **4-GiB memory limit** (`4,294,967,296` bytes). Docker inspection shows the configured limits, not present utilization; verify use with `docker stats`. These appear to be defaults or settings on the existing Minikube profile: the reviewed `main.tf` did not explicitly set CPU/memory attributes. Do **not** assume this means Terraform has declared 2 CPUs/4 GiB.

**Discrepancy:** The Kubernetes Node object previously reported `cpu=16`, `memory=16007244Ki` (~15.27 GiB) allocatable. This is much higher than the Docker container's configured limits. A known class of Docker-driver / cgroup reporting discrepancies can lead the scheduler to advertise more capacity than the Docker node can actually consume. Treat the Docker container's configured limits as the practical constraint pending direct runtime verification, and **do not size workloads based on the Kubernetes 16 CPU / 15.27 GiB figure**. No cluster replacement or Terraform change is justified solely by this reading. The cluster is Running/Ready and system Pods are Running.

**Next read-only command (check actual use and Docker-observed limit):**

```bash
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}' devops-gitops
```

Then consider examining whether the node's cgroup limit reflects Docker HostConfig, Kubernetes Pod requests, and the workstation's real headroom **before** deciding whether to increase cluster CPU/memory for Argo CD. 4 GiB might suffice for a small app and basic GitOps lab but could become tight once more components run; monitor first. Do not run `terraform apply`, `minikube delete`, or modify resources yet.

**Repository reminder:** Keep this runbook and Terraform files in GitHub, and container images in Docker Hub. The final `.gitignore` rule-match check remains pending before Git push:

```bash
git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env
```


### Checkpoint 18 — 2026-12-21 — Docker runtime utilization (PASS: baseline measured; monitor as workloads grow)

**Environment:** Git Bash, Windows 11 Home, `~/devops-cicd-gitops-project/terraform`, branch `feature/terraform-minikube-setup`. No files or infrastructure were changed by this diagnostic.

**Commands and actual output — two read-only snapshots:**

```bash
docker stats --no-stream devops-gitops
# CONTAINER ID   NAME            CPU %     MEM USAGE / LIMIT   MEM %     NET I/O         BLOCK I/O        PIDS
# eb295b577fad   devops-gitops   30.01%    600.6MiB / 4GiB     14.66%    205kB / 284kB   938MB / 28.5MB   365
# eb295b577fad   devops-gitops   13.21%    610.5MiB / 4GiB     14.90%    205kB / 284kB   941MB / 28.8MB   366
```

**Interpretation:** Docker currently reports ~600–611 MiB RAM used out of the configured 4 GiB container limit (14.66–14.90%), with approximately 3.4 GiB of *nominal difference to the limit at the time of measurement*. This is not a guarantee that all of that RAM will be freely available to a newly scheduled Pod; caches, system processes, and transient usage matter. CPU percentage fluctuated between 30.01% and 13.21% across snapshots. These CPU percentages reflect sampled CPU use (roughly 0.30 and 0.13 of one logical CPU of work, respectively), **not** 30% and 13% of the 2-CPU quota. PIDs 365/366 reflect tasks/processes/threads, not an error by themselves. Block I/O is cumulative, not evidence of current saturation.

**Result:** PASS for baseline measurement; no immediate evidence of memory saturation or need to resize the cluster. The underlying Docker node's configured 2 CPUs/4 GiB remains the planning constraint; the 16 CPU/15.27 GiB Kubernetes allocatable reading is inconsistent and must not be treated as true usable quota. Four GiB is a reasonable starting point for a small app plus basic GitOps practice, but **Argo CD capacity is not proven yet**; watch memory usage, Pod requests/limits, events, scheduling and OOM kills as services are deployed. Do not change Terraform/Minikube resource settings on current evidence alone.

**Next one-step security check before Git push:**

```bash
git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env
```

Each listed example should match an ignore rule. If any do not, fix `.gitignore` before staging/pushing changes. Prior `git -C .. ls-files | grep -Ei '(\.tfstate|\.tfplan$|tfplan$|\.tfvars|\.pem$|\.key$|\.env$|kubeconfig$)' || true` returned no tracked filenames of those types; the lockfile is intentionally tracked. Avoid publishing raw state, plans, secrets or kubeconfig. Once ignore rules are proven, review `git status --short`, stage only deliberate changes, commit the runbook to GitHub, then inspect the actual application scaffold; publish only built images to Docker Hub.

**Reference:** Docker CLI `docker container stats` documentation: https://docs.docker.com/reference/cli/docker/container/stats/


### Checkpoint 19 — 2026-12-21 — `.gitignore` rule-matching audit (PASS)

**Context:** Executed in Git Bash at `~/devops-cicd-gitops-project/terraform`, branch `feature/terraform-minikube-setup`. This is the outstanding test requested after the tracked-file scan.

**Command and observed output:**

```bash
git check-ignore -v --no-index terraform.tfstate terraform.tfstate.backup cluster.tfplan terraform.tfvars .env
# .gitignore:5:*.tfstate     terraform.tfstate
# .gitignore:6:*.tfstate.*   terraform.tfstate.backup
# .gitignore:13:*.tfplan     cluster.tfplan
# .gitignore:9:*.tfvars      terraform.tfvars
# .gitignore:21:.env         .env
```

**Assessment: PASS.** All five representative sensitive/generated filenames match the intended `.gitignore` patterns. Earlier read-only `git -C .. ls-files | grep -Ei '(\.tfstate|\.tfplan$|tfplan$|\.tfvars|\.pem$|\.key$|\.env$|kubeconfig$)' || true` returned no matching *tracked filenames*, and `.terraform.lock.hcl` was correctly tracked. These tests verify present ignore behavior and the current index for selected filename classes. They **do not** scan all file content for secrets, rule out unusual plan filenames (for example `myplan.bin`), or show that no secret has ever appeared in Git history. Inspect staged changes before committing.

**Next — Git pre-commit checkpoint (read-only):**

```bash
git status --short
git diff --check
```

Record the output. Then deliberately stage the `.tf` files, root `.gitignore`, Terraform `.terraform.lock.hcl`, and the updated Markdown runbook (place the runbook in the repository, for example under `docs/`, if it is not already there). Use targeted `git add` commands rather than an unreviewed `git add .`. Before committing or pushing, review `git diff --cached --name-only` and `git diff --cached --check` and manually inspect any staged contents for credentials. Keep Terraform state/plan, kubeconfig, and secrets out of Git. Do not run `terraform apply` or `minikube delete`; cluster is already healthy, and the prior plan showed no changes.

**Next project work after commit:** Identify application scaffold (tutorial uses Flask), test it locally, build/publish the image to Docker Hub, and deploy via Helm and Argo CD. The runbook belongs in GitHub, not Docker Hub.

### Checkpoint 20 — 2026-12-21 — Git working-tree and line-ending check (PASS with review pending)

**Working directory:** `~/devops-cicd-gitops-project/terraform` on branch `feature/terraform-minikube-setup`.

**Commands and observed results:**

```bash
git status --short
#  M provider.tf
# ?? backend.tf
# ?? main.tf
# ?? outputs.tf
# ?? variables.tf

git diff --check
# warning: in the working copy of 'terraform/provider.tf', LF will be replaced by CRLF the next time Git touches it
```

**Interpretation:** `provider.tf` is already tracked but locally modified. `backend.tf`, `main.tf`, `outputs.tf`, and `variables.tf` exist but are **untracked**—they have not yet been staged or committed. The `git diff --check` output is a **Git line-ending normalization warning**, typically caused by Windows `core.autocrlf` behavior; it is not evidence of a Terraform configuration error or a whitespace check failure. The warning alone is not a reason to rewrite the file. At this checkpoint the user has not yet shown the `provider.tf` diff or the repository-wide status, so the content of the modification and other changes outside `terraform/` are not reviewed.

**Status:** Read-only pre-commit checks performed; **STAGING NOT AUTHORIZED YET**. Before staging:

```bash
git diff -- provider.tf
git -C .. status --short
```

Inspect the provider changes for unintended values, credentials or changes inconsistent with the validated infrastructure. Verify whether `docs/RUNBOOK.md` or another runbook is inside the repository and is included in the eventual commit; the downloadable runbook from ChatGPT does **not** automatically become a Git-tracked file. Confirm the staged file list with `git diff --cached --name-only`, inspect staged content, and run `git diff --cached --check` before committing. Keep `.terraform.lock.hcl` tracked and all Terraform state, plans and secrets ignored. No `terraform apply`, `terraform destroy`, or cluster re-creation is required for this Git review.

### Checkpoint 21 — 2026-12-21 — Provider diff reviewed, ready for controlled staging

**Source:** User-provided output from `git diff -- provider.tf` and `git -C .. status --short`, run in `~/devops-cicd-gitops-project/terraform`, branch `feature/terraform-minikube-setup`.

**Observed repository status:**

```text
 M terraform/provider.tf
?? terraform/backend.tf
?? terraform/main.tf
?? terraform/outputs.tf
?? terraform/variables.tf
```

**Provider diff summary:** Previously tracked provider declarations lacked explicit versions; the working version pins `scott-the-programmer/minikube` to `0.8.1` and `hashicorp/kubernetes` to `3.6.0`. It also adds the `provider "minikube"` block with `kubernetes_version = var.kubernetes_version`, and a `provider "kubernetes"` block using host and certificate outputs from `minikube_cluster.cluster`. This matches the complete working `provider.tf` shared earlier. `terraform validate` succeeded and `terraform plan -detailed-exitcode` returned 0/no changes. The console diff was partly paginated/truncated; no need to alter the provider based solely on the pager display. The duplicated `required_version` line in one pasted fragment appeared in a partial/overlapping terminal capture; the later complete diff and previously supplied file show only one such line, and validation was successful. **No evidence of duplicate Terraform settings in the actual file.**

**Terminal note:** `(END)` and `~` are `less` pager display markers, not added Terraform lines. Press `q` to exit. Use `git --no-pager diff -- terraform/provider.tf` from the repo root if the full diff is needed. Do **not** type `$` (shell prompt) or copy diff `+`/`-` markers as commands. The `LF will be replaced by CRLF` message is a Git line-ending warning, not a Terraform syntax failure.

**Disposition:** Provider diff is consistent with the intended local cluster and static/runtime checks. The four other `.tf` files are still untracked; **nothing has been committed or pushed**. The downloadable runbook has not been shown to be inside the Git repository. Save this runbook under `docs/END_TO_END_DEVOPS_RUNBOOK.md` before staging.

**Controlled Git staging and inspection, from repository root (only after the runbook is saved under docs):**

```bash
cd ..
git add -- terraform/provider.tf terraform/backend.tf terraform/main.tf terraform/outputs.tf terraform/variables.tf docs/END_TO_END_DEVOPS_RUNBOOK.md
git diff --cached --name-only
git diff --cached --check
git --no-pager diff --cached --stat
```

**Security gate:** Inspect the actual staged patch (`git --no-pager diff --cached`), particularly the new files, for secrets and accidentally included/generated files. Check `git status --short`. If the staged content is safe and matches the lab, commit with a descriptive message, then verify the remote and push the feature branch through a review/PR workflow. Never commit `.terraform/`, `terraform.tfstate*`, `.tfplan`, private keys, tokens or kubeconfig. Keep `.terraform.lock.hcl` tracked. Docker Hub is for images; GitHub is for code, IaC and the runbook.

**Next checkpoint:** Confirm runbook's repo path, stage the six named files and review staged diff before commit. No Terraform apply or cluster restart is required.

### Checkpoint 22 — 2026-12-21 — Terraform staged; runbook file not yet present locally

**Source:** User-provided Git Bash output from repository root `~/devops-cicd-gitops-project` on branch `feature/terraform-minikube-setup`.

**Commands and evidence:**

```text
$ git add terraform/provider.tf terraform/backend.tf terraform/main.tf terraform/outputs.tf terraform/variables.tf
warning: ... LF will be replaced by CRLF ... (for each .tf file)

$ git add docs/END_TO_END_DEVOPS_RUNBOOK.md
fatal: pathspec 'docs/END_TO_END_DEVOPS_RUNBOOK.md' did not match any files

$ git diff --cached --name-only
terraform/backend.tf
terraform/main.tf
terraform/outputs.tf
terraform/provider.tf
terraform/variables.tf

$ git diff --cached --check
(no output)
```

**Assessment:** All five intended Terraform source files are staged, and the staged whitespace check returned no issues. The LF→CRLF notices are line-ending conversion warnings and do not block this commit. The runbook staging failed because `docs/END_TO_END_DEVOPS_RUNBOOK.md` does not exist at that location on the user's Windows machine. A sandbox download link is not automatically a file in the user's local Git checkout. Do not claim the runbook has been committed or pushed.

**Resolution, from repo root:**

1. Create the folder if missing: `mkdir -p docs`.
2. Download the current runbook from the ChatGPT link and save or move that `.md` file to `devops-cicd-gitops-project/docs/END_TO_END_DEVOPS_RUNBOOK.md`. If it was saved to `~/Downloads/END_TO_END_DEVOPS_RUNBOOK.md`, use `cp ~/Downloads/END_TO_END_DEVOPS_RUNBOOK.md docs/`; check the actual downloaded filename first.
3. Verify the file exists: `ls -l docs/END_TO_END_DEVOPS_RUNBOOK.md`.
4. Stage: `git add -- docs/END_TO_END_DEVOPS_RUNBOOK.md`.
5. Inspect: `git diff --cached --name-only`, `git diff --cached --check`, `git --no-pager diff --cached --stat`, and `git --no-pager diff --cached` (review staged content for secrets); only then commit and push the feature branch through a PR.

**Checkpoint status:** Terraform staging **PASS**; runbook placement/staging **BLOCKED pending local save**; Git commit/push **NOT YET DONE**. Do not run `terraform apply` for this Git-only issue.

### Checkpoint 23 — 2026-12-21 — Runbook copy failed: download missing locally

**Observed:** From repository root, `mkdir -p docs` succeeded, but `cp ~/Downloads/END_TO_END_DEVOPS_RUNBOOK.md docs/` failed twice with `cannot stat '/c/Users/laura/Downloads/END_TO_END_DEVOPS_RUNBOOK.md': No such file or directory`. This means the source file is **not at that exact Windows Downloads path**; it does not indicate a Git or Terraform problem. The five `.tf` files remain staged; runbook has not been staged or committed.

**Resolution:** Download the runbook from the provided ChatGPT attachment link; when saving, choose `C:\Users\laura\devops-cicd-gitops-project\docs\END_TO_END_DEVOPS_RUNBOOK.md` as the destination (the `docs` directory already exists). Alternatively, locate the file in Windows Explorer and copy it into that directory. Then run from the repository root:

```bash
ls -l docs/END_TO_END_DEVOPS_RUNBOOK.md
git add -- docs/END_TO_END_DEVOPS_RUNBOOK.md
git diff --cached --name-only
git diff --cached --check
git --no-pager diff --cached --stat
```

**Expected:** Six staged files: five Terraform configurations and `docs/END_TO_END_DEVOPS_RUNBOOK.md`. Manually review staged content for credentials before committing. No need to re-run `terraform apply`, restart Minikube, or re-stage the five `.tf` files.

**Status:** Awaiting local runbook placement and staged verification. Git commit/push not yet completed.
