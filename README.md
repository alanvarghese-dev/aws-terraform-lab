# AWS Terraform Lab

A hands-on cloud and platform engineering learning repository focused on AWS infrastructure provisioning, configuration management, Kubernetes, GitOps, and cloud-native application deployment.

## Objectives

- Provision AWS infrastructure declaratively using Terraform.
- Configure compute instances using Ansible over AWS Systems Manager (no public SSH).
- Build reusable Terraform modules and Ansible roles.
- Provision Kubernetes infrastructure using Amazon EKS.
- Implement GitOps workflows using FluxCD.
- Deploy PostgreSQL using CloudNativePG.
- Deploy and operate n8n on Kubernetes.
- Implement security hardening, monitoring, and observability practices.
- Document deployment, verification, and cleanup procedures for every phase.

## Technology Stack

| Area | Technology | Stage |
| --- | --- | --- |
| Cloud | AWS (`ap-south-1`) | Active |
| Infrastructure as Code | Terraform (`>= 1.6.0, < 2.0.0`, `mise` pins `1.17`) | Active |
| Configuration Management | Ansible (`ansible-core` + `amazon.aws` collection) | Active |
| Tool Version Management | [mise](https://mise.jdx.run/) | Active |
| Development Environment | Dev Container (Ubuntu 26.04 + AWS Session Manager Plugin) | Active |
| Python Packaging | Python & `uv` | Active |
| Managed Kubernetes | Amazon EKS (`1.36` default in Phase 03) | Active |
| Kubernetes CLI | `kubectl` | Active |
| Package Management | Helm | Active (tooling pinned) |
| Containers | Docker | Planned |
| GitOps | FluxCD | Planned |
| Database | PostgreSQL | Planned |
| Database Operator | CloudNativePG | Planned |
| Application | n8n | Planned |
| Monitoring | Prometheus and Grafana | Planned |
| Version Control | Git and GitHub | Active |

## Project Roadmap

| Phase | Project | Status |
| --- | --- | --- |
| 01 | [Basic EC2 with Terraform and Ansible](./01-basic-vm/README.md) | 🚧 In progress (code & screenshots added) |
| 02 | [Terraform Modules and Ansible Roles](./02-terraform-modules/README.md) | 🚧 In progress (code & screenshots added) |
| 03 | [EKS Provisioning with Terraform](./03-eks-terraform/README.md) | 🚧 In progress (code & screenshots added) |
| 04 | Kubernetes Infrastructure | ⏳ Planned |
| 05 | FluxCD GitOps | ⏳ Planned |
| 06 | CloudNativePG | ⏳ Planned |
| 07 | EKS and Kubernetes Hardening | ⏳ Planned |
| 08 | End-to-End n8n Platform | ⏳ Planned |
| 09 | Prometheus and Grafana Monitoring | ⏳ Planned |
| 10 | Documentation and Onboarding | ⏳ Planned |

## Repository Structure

```text
.
├── .devcontainer/
│   ├── Dockerfile                  # Ubuntu 26.04 base image with mise and SSM plugin
│   └── devcontainer.json           # Runs `mise trust && mise install` on creation
├── 01-basic-vm/
│   ├── README.md                   # Phase 01 guide and runbook
│   ├── ansible/                    # Dynamic EC2 inventory, SSM vars, and playbook
│   └── terraform/                  # Flat EC2, IAM, security group, and S3 transfer bucket
├── 02-terraform-modules/
│   ├── README.md                   # Phase 02 guide and runbook
│   ├── ansible/
│   │   ├── inventory/              # Dynamic EC2 inventory and SSM group_vars
│   │   ├── playbooks/site.yml      # Role-based playbook
│   │   └── roles/                  # Reusable roles: common, packages, webserver
│   └── terraform/
│       ├── main.tf                 # Root composition calling local modules
│       ├── s3.tf                   # Temporary Ansible SSM transfer bucket
│       └── modules/                # Local modules: networking, security, compute
├── 03-eks-terraform/
│   ├── README.md                   # Phase 03 guide and runbook
│   └── terraform/
│       ├── main.tf                 # Root composition calling vpc and eks modules
│       ├── output.tf               # cluster_name & kubeconfig_command outputs
│       ├── provider.tf             # AWS provider with P3 default_tags
│       ├── variables.tf            # Region, version, and validated allowed_cidrs
│       ├── versions.tf             # Terraform & AWS provider constraints
│       └── modules/                # Local modules: vpc, eks
├── docs/
│   ├── architecture/
│   │   ├── README.md               # Architecture documentation (Phases 01–03)
│   │   └── phase-1-basic-vm.mmd    # Phase 01 Mermaid diagram
│   └── screenshots/
│       ├── 01-basic-vm/            # Captured screenshots for Phase 01
│       ├── 02-terraform-modules/   # Captured screenshots for Phase 02
│       └── 03-eks-terraform/       # Captured screenshots for Phase 03
├── .editorconfig
├── .gitignore
├── mise.toml                       # Pinned CLI tools (terraform, aws-cli, python, uv, ansible-core, kubectl, helm)
└── README.md
```

Future phase directories (`04-k8s-infrastructure/` through `10-onboarding/`) will be added as implementation begins.

## Development Environment

### Option 1: Dev Container (recommended)

Open this repository in a Dev Container-compatible tool (VS Code, DevPod, etc.). The container defined in [`.devcontainer/`](./.devcontainer/) uses `mcr.microsoft.com/devcontainers/base:ubuntu26.04` and automatically provides:

- `mise` (activated in both `bash` and `zsh`)
- AWS Session Manager Plugin (`session-manager-plugin`)
- All tools declared in [`mise.toml`](./mise.toml) via `postCreateCommand`:

```bash
mise trust && mise install
```

### Option 2: Local Setup

Install [`mise`](https://mise.jdx.run/) and the [AWS Session Manager Plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html), then install the pinned toolchain:

```bash
mise trust && mise install
```

Tools installed by [`mise.toml`](./mise.toml):

- `terraform = "1.17"`
- `aws-cli = "2"`
- `python = "latest"`
- `uv = "latest"`
- `pipx:ansible-core` (with `boto3` and `botocore[crt]`)
- `kubectl = "latest"`
- `helm = "latest"`

## Getting Started

1. Configure AWS credentials locally (never commit credentials or `.tfvars` files).
2. Phase 01 — Single EC2 with SSM: [01-basic-vm/README.md](./01-basic-vm/README.md).
3. Phase 02 — Modular Terraform & Ansible roles: [02-terraform-modules/README.md](./02-terraform-modules/README.md).
4. Phase 03 — Amazon EKS cluster with Terraform: [03-eks-terraform/README.md](./03-eks-terraform/README.md).
5. Review the architecture documentation: [docs/architecture/README.md](./docs/architecture/README.md).

## Project Principles

- Infrastructure is provisioned declaratively with Terraform.
- Configuration is repeatable and idempotent with Ansible.
- Git is the source of truth for GitOps-managed resources.
- Credentials, secrets, kubeconfigs, state files, plans, and local `.tfvars` files are never committed (see [`.gitignore`](./.gitignore)).
- Every deployment has a verification and cleanup procedure.
- Implemented, verified, and planned work are clearly distinguished.
