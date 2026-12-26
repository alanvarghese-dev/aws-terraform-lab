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
| Containers | Docker | Planned |
| Orchestration | Kubernetes | Planned |
| Managed Kubernetes | Amazon EKS | Planned |
| Package Management | Helm | Planned |
| GitOps | FluxCD | Planned |
| Database | PostgreSQL | Planned |
| Database Operator | CloudNativePG | Planned |
| Application | n8n | Planned |
| Monitoring | Prometheus and Grafana | Planned |
| Version Control | Git and GitHub | Active |

## Project Roadmap

| Phase | Project | Status |
| --- | --- | --- |
| 01 | [Basic EC2 with Terraform and Ansible](./01-basic-vm/README.md) | Completed |
| 02 | Terraform Modules and Ansible Roles | ⏳ Planned |
| 03 | EKS Provisioning with Terraform | ⏳ Planned |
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
│   ├── Dockerfile              # Ubuntu 26.04 base image with mise and SSM plugin
│   └── devcontainer.json       # Runs `mise trust && mise install` on creation
├── 01-basic-vm/
│   ├── README.md               # Phase 01 guide and runbook
│   ├── ansible/                # Dynamic EC2 inventory, SSM vars, and playbook
│   └── terraform/              # EC2, IAM, security group, and S3 transfer bucket
├── docs/
│   └── architecture/
│       ├── README.md           # Architecture documentation index
│       └── phase-1-basic-vm.mmd # Phase 01 Mermaid diagram
├── .editorconfig
├── .gitignore
├── mise.toml                   # Pinned CLI tools (terraform, aws-cli, python, uv, ansible-core)
└── README.md
```

Future phase directories (`02-terraform-modules/` through `10-onboarding/`) will be added as implementation begins.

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

## Getting Started

1. Configure AWS credentials locally (never commit credentials or `.tfvars` files).
2. Follow the Phase 01 guide: [01-basic-vm/README.md](./01-basic-vm/README.md).
3. Review the architecture notes: [docs/architecture/README.md](./docs/architecture/README.md).

## Project Principles

- Infrastructure is provisioned declaratively with Terraform.
- Configuration is repeatable and idempotent with Ansible.
- Git is the source of truth for GitOps-managed resources.
- Credentials, secrets, state files, plans, and local `.tfvars` files are never committed (see [`.gitignore`](./.gitignore)).
- Every deployment has a verification and cleanup procedure.
- Implemented, verified, and planned work are clearly distinguished.
