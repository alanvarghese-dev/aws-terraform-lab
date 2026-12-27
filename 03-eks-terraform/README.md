# Phase 03 — EKS Provisioning with Terraform

> **Status:** 🚧 In progress — Dedicated VPC and EKS Terraform modules are implemented and ready for end-to-end verification.

## Objective

Provision a dedicated VPC and an **Amazon EKS** cluster with a managed node group using local Terraform modules (`vpc` and `eks`), restricting public API access to explicit CIDRs and using cost-conscious defaults for lab use.

## Architecture

Phase 03 introduces a dedicated network and managed Kubernetes control plane:

1. **VPC Module (`modules/vpc`)** — Creates a dedicated VPC (`10.30.0.0/16` default), Internet Gateway, public subnets across at least two Availability Zones tagged with `kubernetes.io/role/elb = "1"`, and public route table associations.
2. **EKS Module (`modules/eks`)** — Provisions the EKS control plane (`authentication_mode = "API"`, `support_type = "STANDARD"`), IAM roles and managed policies for both cluster and nodes, and an `AL2023_x86_64_STANDARD` managed node group (`t3.medium`, `min=1`, `desired=2`, `max=2`, `20 GiB` disk).
3. **API Endpoint Access** — Enables both private endpoint access (for nodes) and public endpoint access locked strictly to `var.allowed_cidrs` (rejects empty lists and `0.0.0.0/0`).

See [`docs/architecture/README.md`](../docs/architecture/README.md) for the Phase 03 architecture diagram.

## Directory Structure

```text
03-eks-terraform/
├── README.md
└── terraform/
    ├── main.tf
    ├── output.tf
    ├── provider.tf
    ├── variables.tf
    ├── versions.tf
    └── modules/
        ├── eks/
        │   ├── main.tf
        │   ├── output.tf
        │   └── variables.tf
        └── vpc/
            ├── main.tf
            ├── output.tf
            └── variables.tf
```

> **Note:** Local files such as `terraform.tfvars`, `*.tfstate*`, `*.tfplan`, and `kubeconfig*` are gitignored and not committed to the repository.

## Infrastructure (Terraform)

Provider requirements in [`terraform/versions.tf`](./terraform/versions.tf):

- Terraform: `>= 1.6.0, < 2.0.0`
- `hashicorp/aws`: `>= 5.0, < 7.0`

Default tags applied to all resources in [`terraform/provider.tf`](./terraform/provider.tf):

- `Project = var.project_name`
- `Environment = var.environment`
- `ManagedBy = "Terraform"`
- `Phase = "P3"`

Resource naming prefix in [`terraform/main.tf`](./terraform/main.tf):

- `local.name = "${var.project_name}-${var.environment}"` (default: `aws-terraform-lab-p3`)

### Root Input Variables

Defined in [`terraform/variables.tf`](./terraform/variables.tf):

| Variable | Type | Default | Validation / Notes |
| --- | --- | --- | --- |
| `aws_region` | `string` | `"ap-south-1"` | AWS region for the cluster and VPC |
| `project_name` | `string` | `"aws-terraform-lab"` | Project identifier used for resource naming |
| `environment` | `string` | `"p3"` | Environment identifier |
| `cluster_version` | `string` | `"1.36"` | Kubernetes version for Amazon EKS |
| `allowed_cidrs` | `list(string)` | *(required)* | Must be non-empty and must **not** contain `"0.0.0.0/0"` |

### Root Outputs

Defined in [`terraform/output.tf`](./terraform/output.tf):

| Output | Description |
| --- | --- |
| `cluster_name` | EKS cluster name from `module.eks` |
| `kubeconfig_command` | Ready-to-run `aws eks update-kubeconfig --region ... --name ...` command |

### Local Modules

#### `modules/vpc`

Defined in [`terraform/modules/vpc/`](./terraform/modules/vpc/):

- **Data source:** `aws_availability_zones.available` (`state = "available"`).
- **Resources:**
  - `aws_vpc.this` (`cidr_block` default `"10.30.0.0/16"`, DNS support and hostnames enabled).
  - `aws_internet_gateway.this`.
  - `aws_subnet.public` (`count = var.subnet_count`, default `2`, validated `>= 2`; `cidrsubnet(cidr_block, 8, count.index)`, `map_public_ip_on_launch = true`, tagged `kubernetes.io/role/elb = "1"`).
  - `aws_route_table.public` (`0.0.0.0/0` → Internet Gateway) and `aws_route_table_association.public`.
- **Output:** `public_subnet_ids` with `depends_on = [aws_route_table_association.public]` so routes are ready before EKS nodes launch.

> **Known minor quirks in `modules/vpc/main.tf`:**
> - `aws_vpc.this` currently sets `Name = "${var.name}-${var.name}-vpc"` (duplicates `var.name`).
> - `aws_route_table_association.public` uses hardcoded `count = 2` instead of `var.subnet_count`, so keep `subnet_count = 2` unless that line is updated.

#### `modules/eks`

Defined in [`terraform/modules/eks/`](./terraform/modules/eks/):

- **Inputs:** `name`, `cluster_version`, `subnet_ids`, `allowed_cidrs`, `instance_type` (default `"t3.medium"`).
- **Cluster (`aws_eks_cluster.this`):**
  - `authentication_mode = "API"` with `bootstrap_cluster_creator_admin_permissions = true`.
  - `upgrade_policy { support_type = "STANDARD" }` to avoid extended-support pricing.
  - `endpoint_private_access = true` (nodes) and `endpoint_public_access = true` restricted to `var.allowed_cidrs`.
  - `depends_on = [aws_iam_role_policy_attachment.cluster]`.
- **Node group (`aws_eks_node_group.this`):**
  - Name: `${var.name}-nodes`
  - AMI type: `AL2023_x86_64_STANDARD`
  - Instance type: `var.instance_type` (default `t3.medium`)
  - Disk size: `20 GiB`
  - Scaling: `min_size = 1`, `desired_size = 2`, `max_size = 2`
  - `depends_on = [aws_iam_role_policy_attachment.node]`.
- **IAM roles & managed policies:**
  - Cluster role (`${var.name}-cluster`, `eks.amazonaws.com`): `AmazonEKSClusterPolicy`.
  - Node role (`${var.name}-node`, `ec2.amazonaws.com`): `AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy`, `AmazonEC2ContainerRegistryReadOnly`.
- **Output:** `cluster_name`.

## Deployment Workflow

### 1. Verify AWS credentials and required tools

`mise.toml` pins `terraform`, `aws-cli`, `kubectl`, and `helm`:

```bash
aws sts get-caller-identity
terraform version
kubectl version --client
helm version
```

### 2. Configure `allowed_cidrs` locally

Create a local `03-eks-terraform/terraform/terraform.tfvars` (gitignored) with your current public IP `/32` CIDR:

```hcl
allowed_cidrs = ["<your-public-ip>/32"]
```

Do **not** use `0.0.0.0/0` — Terraform validation will reject it.

### 3. Provision the VPC and EKS cluster

```bash
cd 03-eks-terraform/terraform
terraform init
terraform validate
terraform plan -out=p3.tfplan
terraform apply p3.tfplan
```

### 4. Configure `kubectl` and verify the cluster

```bash
aws eks update-kubeconfig \
  --region ap-south-1 \
  --name "$(terraform output -raw cluster_name)"

kubectl get nodes -o wide
kubectl get pods -A
```

### 5. Clean up EKS resources

Destroy the cluster when you finish the lab to avoid ongoing control plane and worker node charges:

```bash
terraform destroy
```

If later phases deploy Kubernetes LoadBalancer services or persistent volumes, delete those first so `terraform destroy` can remove the VPC and subnets cleanly.

## Verification Criteria

- [ ] `terraform init` and `terraform validate` succeed across `vpc` and `eks` modules.
- [ ] Validation rejects empty `allowed_cidrs` and `0.0.0.0/0`.
- [ ] Dedicated VPC, IGW, and 2 public subnets (`kubernetes.io/role/elb = "1"`) are created across two AZs.
- [ ] EKS control plane reaches `ACTIVE` state on `support_type = "STANDARD"` with `authentication_mode = "API"`.
- [ ] Managed node group (`AL2023_x86_64_STANDARD`, `t3.medium`) reaches `ACTIVE` and nodes report `Ready` in `kubectl get nodes`.
- [ ] `kubectl get pods -A` shows core system pods running.
- [ ] `terraform destroy` removes the node group, cluster, IAM roles, and VPC cleanly.

## Cost Management

EKS incurs hourly charges for both the control plane and worker nodes:

- **EKS control plane** hourly charge (kept on `support_type = "STANDARD"` to avoid extended-support surcharges).
- **Worker nodes:** `2 × t3.medium` by default (`desired_size = 2`, `20 GiB` disk each) plus public IPv4 addresses (`map_public_ip_on_launch = true`).
- Always run `terraform destroy` once verification is complete.

## Architecture Reference

See [`docs/architecture/README.md`](../docs/architecture/README.md) for the Phase 03 VPC and EKS module diagram.

## Screenshots

Captured screenshots for Phase 03 are stored in [`docs/screenshots/03-eks-terraform/`](../docs/screenshots/03-eks-terraform/):

- `screenshot-2026-12-28_01-27-46-alacritty.png`
- `screenshot-2026-12-28_02-21-32-alacritty.png`
- `screenshot-2026-12-28_03-37-57-firefox-developer-editio.png`
- `screenshot-2026-12-28_03-43-39-alacritty.png`
- `screenshot-2026-12-28_03-43-56-firefox-developer-editio.png`
- `screenshot-2026-12-28_03-44-11-firefox-developer-editio.png`
- `screenshot-2026-12-28_03-44-25-firefox-developer-editio.png`
- `screenshot-2026-12-28_04-18-27-alacritty.png`
- `screenshot-2026-12-28_04-19-49-firefox-developer-editio.png`
- `screenshot-2026-12-28_04-20-07-firefox-developer-editio.png`
- `screenshot-2026-12-28_04-33-11-alacritty.png`

