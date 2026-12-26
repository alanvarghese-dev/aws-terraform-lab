
# Architecture Documentation

This directory contains architecture diagrams for the AWS
Terraform Lab.

## Phase 1 - Basic EC2 Provisioning

File: `phase-1-basic-vm.mmd`

Demonstrates the interaction between:

- DevPod development environment.
- Terraform.
- AWS default VPC.
- EC2.
- IAM instance profile.
- AWS Systems Manager.
- Ansible.

## Architecture conventions

- Terraform provisions AWS infrastructure.
- Ansible configures the operating system.
- AWS Systems Manager provides instance management access.
- No SSH access from the public internet is required.
- Temporary resources are destroyed after verification.

