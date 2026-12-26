
# Phase 01 - Basic EC2 Provisioning with Terraform and Ansible

## Objective

Provision a basic AWS EC2 instance using Terraform and configure
its operating system using Ansible.

This phase introduces the infrastructure provisioning and
configuration management workflow.

## Architecture

The architecture consists of:

1. DevPod development environment.
2. Terraform for infrastructure provisioning.
3. AWS default VPC and subnet.
4. EC2 running Amazon Linux 2023.
5. IAM instance profile for Systems Manager.
6. AWS Systems Manager for remote management.
7. Ansible for operating system configuration.

See:
`../../docs/architecture/phase-1-basic-vm.mmd`

## Infrastructure

| Resource | Purpose |
|---|---|
| Default VPC | Existing AWS network |
| Default subnet | Existing subnet for EC2 |
| Security group | Restrict instance traffic |
| IAM role | Grant EC2 Systems Manager permissions |
| Instance profile | Attach IAM role to EC2 |
| EC2 | Compute instance |

## Configuration Management

Ansible will:

- Install required system packages.
- Create an application user.
- Install and configure a web server.
- Ensure services are enabled and running.
- Verify the service configuration.

## Access

AWS Systems Manager Session Manager will be used instead
of exposing SSH to the public internet.

Ansible SSM connection support will be evaluated before
the final connection implementation.

## Deployment Workflow

1. Verify AWS credentials.
2. Verify required tools.
3. Initialize Terraform.
4. Validate Terraform configuration.
5. Generate and review Terraform plan.
6. Apply approved infrastructure changes.
7. Verify EC2 registration in Systems Manager.
8. Execute the Ansible playbook.
9. Verify the configured service.
10. Destroy temporary AWS infrastructure.
11. Verify resource cleanup.

## Verification Criteria

- EC2 instance reaches running state.
- Instance registers with Systems Manager.
- Ansible connects successfully.
- Configuration playbook completes.
- Web server responds successfully.
- Terraform destroy completes.
- No unintended AWS resources remain.

## Cost Management

The instance will only run during the learning exercise.

Before deployment, verify:
- EC2 pricing in ap-south-1.
- Applicable Free Tier allowances.
- EBS storage charges.
- Public IPv4 charges, if applicable.

## Status

IN PROGRESS

## Lessons Learned

To be completed after implementation.

