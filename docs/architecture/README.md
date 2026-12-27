# Architecture Documentation

This directory contains architecture diagrams for the AWS Terraform Lab.

## Phase 1 — Basic EC2 Provisioning

Source diagram: [`phase-1-basic-vm.mmd`](./phase-1-basic-vm.mmd)

```mermaid
flowchart TB
    subgraph DEV["Development Environment"]
        A["Developer"]
        B["DevPod"]
        C["mise"]
        D["Terraform"]
        E["Ansible"]
        A --> B
        B --> C
        C --> D
        C --> E
    end

    subgraph AWS["AWS - ap-south-1"]
        F["Default VPC"]
        G["Default Subnet"]
        H["Security Group"]
        I["IAM Role"]
        J["Instance Profile"]
        K["EC2 - Amazon Linux 2023"]
        L["Systems Manager"]
        M["SSM Agent"]

        F --> G
        H --> K
        I --> J
        J --> K
        G --> K
        K --> M
        M <--> L
    end

    D --> F
    D --> G
    D --> H
    D --> I
    D --> K
    E --> L
    E --> K

    subgraph CONFIG["Configuration and Verification"]
        N["Install Packages"]
        O["Create Application User"]
        P["Install Web Server"]
        Q["Verify Service"]
        N --> O --> P --> Q
    end

    K --> N
```

> **Note:** In addition to the components shown above, the Phase 1 Terraform implementation in [`01-basic-vm/terraform/`](../../01-basic-vm/terraform/) provisions an encrypted, private S3 bucket (`s3.tf`) with a 1-day lifecycle expiration rule to stage Ansible SSM file transfers, and the development environment uses the repository's `.devcontainer/` configuration with the AWS Session Manager Plugin pre-installed.

### Components Shown

- Development environment (`DevPod` / Dev Container, `mise`, Terraform, Ansible)
- AWS default VPC and selected default subnet in `ap-south-1`
- Outbound-only security group
- IAM role (`AmazonSSMManagedInstanceCore`) and instance profile
- EC2 instance running Amazon Linux 2023 with SSM Agent
- AWS Systems Manager for remote access and Ansible transport
- Configuration and verification flow (`git`, `jq`, `nginx`, `appuser`, HTTP verification)

## Phase 2 — Terraform Modules and Ansible Roles

Implementation: [`02-terraform-modules/`](../../02-terraform-modules/)

Phase 2 keeps the same zero-SSH, SSM-only architecture as Phase 1 while decomposing Terraform into local modules (`networking`, `security`, `compute`) and Ansible into reusable roles (`common`, `packages`, `webserver`).

```mermaid
flowchart TB
    subgraph TF["02-terraform-modules/terraform"]
        ROOT["main.tf (Root, P2 tags)"]
        NET["modules/networking"]
        SEC["modules/security (SG + SSM IAM)"]
        CMP["modules/compute (AL2023 EC2)"]
        S3["s3.tf (SSM Transfer Bucket)"]

        ROOT --> NET
        ROOT --> SEC
        ROOT --> CMP
        ROOT --> S3
        NET -->|"vpc_id"| SEC
        NET -->|"subnet_id"| CMP
        SEC -->|"security_group_id, instance_profile_name"| CMP
    end

    subgraph ANS["02-terraform-modules/ansible"]
        INV["inventory/aws_ec2.yml (Tag: Phase=P2)"]
        SITE["playbooks/site.yml"]
        R1["Role: common"]
        R2["Role: packages"]
        R3["Role: webserver (/ + /health)"]

        INV --> SITE
        SITE --> R1 --> R2 --> R3
    end

    CMP -->|"Tags + SSM Agent"| INV
    S3 -.->|"ANSIBLE_SSM_BUCKET"| SITE
```

## Phase 3 — EKS Provisioning with Terraform

Implementation: [`03-eks-terraform/`](../../03-eks-terraform/)

Phase 3 provisions a dedicated VPC (public subnets across two AZs, no NAT Gateway) and an Amazon EKS cluster with API authentication mode, standard upgrade support, CIDR-restricted public API access, and a managed `AL2023_x86_64_STANDARD` node group.

```mermaid
flowchart TB
    subgraph DEV["Developer Environment (mise)"]
        TF["Terraform"]
        KCTL["kubectl + Helm"]
        AWSCLI["AWS CLI"]
    end

    subgraph TFROOT["03-eks-terraform/terraform"]
        ROOT["main.tf (P3 tags, allowed_cidrs validation)"]
        VPCMOD["modules/vpc"]
        EKSMOD["modules/eks"]
        ROOT --> VPCMOD
        ROOT --> EKSMOD
        VPCMOD -->|"public_subnet_ids (routes ready)"| EKSMOD
    end

    subgraph AWS["AWS - ap-south-1"]
        VPC["VPC (10.30.0.0/16) + IGW"]
        SUB["2 Public Subnets (2 AZs, elb=1)"]
        RT["Public Route Table (0.0.0.0/0 -> IGW)"]
        CP["EKS Control Plane (API auth, STANDARD)"]
        NG["Managed Node Group (AL2023, t3.medium, 1-2)"]
        IAM["Cluster & Node IAM Roles"]

        VPC --> SUB
        RT --> SUB
        IAM --> CP
        IAM --> NG
        SUB --> CP
        SUB --> NG
        CP <-->|"Private endpoint"| NG
    end

    TF --> ROOT
    AWSCLI -->|"update-kubeconfig"| KCTL
    KCTL -->|"Public endpoint (allowed_cidrs)"| CP
```

## Architecture Conventions

- Terraform provisions AWS infrastructure declaratively.
- Ansible configures the operating system idempotently.
- AWS Systems Manager provides instance management access.
- No SSH access from the public internet is required.
- Temporary resources are destroyed after verification.
