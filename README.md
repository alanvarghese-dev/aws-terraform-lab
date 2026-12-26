
# AWS Terraform Lab

A hands-on cloud and platform engineering learning project focused
on AWS infrastructure provisioning, configuration management,
Kubernetes, GitOps, and cloud-native application deployment.

## Objectives

- Provision AWS infrastructure using Terraform.
- Configure compute instances using Ansible.
- Build reusable infrastructure modules and Ansible roles.
- Provision Kubernetes infrastructure using Amazon EKS.
- Implement GitOps using FluxCD.
- Deploy PostgreSQL using CloudNativePG.
- Deploy and operate n8n on Kubernetes.
- Implement security and monitoring practices.
- Document deployment, verification, and cleanup procedures.

## Technology Stack

| Area | Technology |
|---|---|
| Cloud | AWS |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| Tool Version Management | mise |
| Containers | Docker |
| Orchestration | Kubernetes |
| Managed Kubernetes | Amazon EKS |
| Package Management | Helm |
| GitOps | FluxCD |
| Database | PostgreSQL |
| Database Operator | CloudNativePG |
| Application | n8n |
| Monitoring | Prometheus and Grafana |
| Version Control | Git and GitHub |

## Project Roadmap

| Phase | Project | Status |
|---|---|---|
| 01 | Basic EC2 with Terraform and Ansible | In progress |
| 02 | Terraform Modules and Ansible Roles | Planned |
| 03 | EKS Provisioning with Terraform | Planned |
| 04 | Kubernetes Infrastructure | Planned |
| 05 | FluxCD GitOps | Planned |
| 06 | CloudNativePG | Planned |
| 07 | EKS and Kubernetes Hardening | Planned |
| 08 | End-to-End n8n Platform | Planned |
| 09 | Prometheus and Grafana Monitoring | Planned |
| 10 | Documentation and Onboarding | Planned |

## Repository Structure

```text
.
├── docs/
│   └── architecture/
├── 01-basic-vm/
├── 02-terraform-modules/
├── 03-eks-terraform/
├── 04-k8s-infrastructure/
├── 05-gitops/
├── 06-cloudnative-pg/
├── 07-eks-hardening/
├── 08-production-n8n/
├── 09-monitoring/
└── 10-onboarding/
```

Future phase directories will be created as implementation begins.

## Project Principles

- Infrastructure is provisioned declaratively.
- Configuration is repeatable and idempotent.
- Git is the source of truth for GitOps-managed resources.
- Credentials and secrets are never committed.
- Every deployment has a verification and cleanup procedure.
- Implemented, verified, and planned work are distinguished.



