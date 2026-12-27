# Phase 01 — Basic EC2 Provisioning with Terraform and Ansible


## Objective

Provision a single Amazon Linux 2023 EC2 instance using Terraform and configure its operating system using Ansible over AWS Systems Manager (SSM), with no SSH port exposed to the public internet.

## Architecture

The Phase 01 setup connects:

1. **Development Environment** — Dev Container with `mise` (`terraform`, `aws-cli`, `python`, `uv`, `ansible-core` with `boto3` and `botocore[crt]`) and the AWS Session Manager Plugin.
2. **Terraform** — Provisions the EC2 instance, outbound-only security group, IAM role/instance profile for SSM, and a temporary encrypted S3 bucket for Ansible SSM file transfers.
3. **Existing AWS Network** — Uses the account's default VPC and the first sorted default subnet (`default-for-az = true`) in the target region (`ap-south-1`).
4. **EC2 Instance** — Amazon Linux 2023 (`x86_64`) resolved dynamically from SSM Parameter Store, with IMDSv2 required and an encrypted `gp3` root volume.
5. **AWS Systems Manager** — Provides remote shell access and Ansible transport without inbound security group rules.
6. **Ansible** — Uses the `amazon.aws.aws_ec2` dynamic inventory plugin and `amazon.aws.aws_ssm` connection plugin to install packages, create a service user, configure Nginx, and verify the HTTP endpoint.

See the architecture diagram in [`docs/architecture/phase-1-basic-vm.mmd`](../docs/architecture/phase-1-basic-vm.mmd) and notes in [`docs/architecture/README.md`](../docs/architecture/README.md).

## Directory Structure

```text
01-basic-vm/
├── README.md
├── ansible/
│   ├── ansible.cfg
│   ├── requirements.yml
│   ├── inventory/
│   │   ├── aws_ec2.yml
│   │   └── group_vars/
│   │       └── all.yml
│   └── playbooks/
│       └── configure-ec2.yml
└── terraform/
    ├── data.tf
    ├── iam.tf
    ├── main.tf
    ├── output.tf
    ├── provider.tf
    ├── s3.tf
    ├── security.tf
    ├── variables.tf
    └── versions.tf
```

> **Note:** Local files such as `terraform.tfvars`, `*.tfstate*`, and `*.tfplan` are gitignored and not committed to the repository.

## Infrastructure (Terraform)

Provider requirements in [`terraform/versions.tf`](./terraform/versions.tf):

- Terraform: `>= 1.6.0, < 2.0.0`
- `hashicorp/aws`: `>= 5.0, < 7.0`

Default tags applied to all resources in [`terraform/provider.tf`](./terraform/provider.tf):

- `Project = var.project_name`
- `Environment = var.environment`
- `ManagedBy = "Terraform"`
- `Phase = "P1"`

### Resources & Data Sources

| File | Resource / Data Source | Purpose |
| --- | --- | --- |
| [`data.tf`](./terraform/data.tf) | `aws_vpc.default`, `aws_subnets.default`, `aws_subnet.selected` | Look up the default VPC and select `sort(default_subnet_ids)[0]` |
| [`data.tf`](./terraform/data.tf) | `aws_ssm_parameter.amazon_linux_2023` | Fetch the latest `al2023-ami-kernel-default-x86_64` AMI ID |
| [`security.tf`](./terraform/security.tf) | `aws_security_group.ec2` | Outbound-only security group (`0.0.0.0/0` egress, no ingress rules) |
| [`iam.tf`](./terraform/iam.tf) | `aws_iam_role.ec2_ssm`, `aws_iam_role_policy_attachment.ssm_core`, `aws_iam_instance_profile.ec2_ssm` | Grant EC2 the `AmazonSSMManagedInstanceCore` managed policy |
| [`s3.tf`](./terraform/s3.tf) | `aws_s3_bucket.ansible_transfer` | Temporary bucket for Ansible SSM file transfers (`force_destroy = true`, public access blocked, `AES256` SSE, 1-day expiration lifecycle rule) |
| [`main.tf`](./terraform/main.tf) | `aws_instance.this` | AL2023 EC2 instance with public IP, SSM instance profile, encrypted `gp3` root volume (`delete_on_termination = true`), IMDSv2 enforced (`http_tokens = "required"`, hop limit `1`), and `standard` CPU credits |

### Input Variables

Defined in [`terraform/variables.tf`](./terraform/variables.tf):

| Variable | Type | Default | Description |
| --- | --- | --- | --- |
| `aws_region` | `string` | `"ap-south-1"` | AWS region for the infrastructure |
| `project_name` | `string` | `"aws-terraform-lab"` | Project identifier used for resource naming |
| `environment` | `string` | `"p1"` | Environment identifier |
| `instance_type` | `string` | `"t3.micro"` | EC2 instance type |
| `root_volume_size_gb` | `number` | `8` | EC2 root EBS volume size in GiB (validated `>= 8`) |

### Outputs

Defined in [`terraform/output.tf`](./terraform/output.tf):

| Output | Description |
| --- | --- |
| `instance_id` | EC2 instance ID |
| `instance_type` | EC2 instance type |
| `private_ip` | Private IP address of the EC2 instance |
| `public_ip` | Public IP address of the EC2 instance |
| `vpc_id` | Existing default VPC ID |
| `subnet_id` | Selected default subnet ID |
| `availability_zone` | Availability zone of the selected subnet |
| `ssm_connection_command` | Ready-to-run `aws ssm start-session` command |
| `ansible_s3_bucket_name` | S3 bucket name for Ansible SSM file transfers |

## Configuration Management (Ansible)

- **Collection requirement** ([`ansible/requirements.yml`](./ansible/requirements.yml)): `amazon.aws` (`>=10.0.0,<13.0.0`).
- **Configuration** ([`ansible/ansible.cfg`](./ansible/ansible.cfg)): sets default inventory to `./inventory/aws_ec2.yml`, disables SSH host key checking, sets `timeout = 60`, `interpreter_python = auto_silent`, and enables the `amazon.aws.aws_ec2` inventory plugin.
- **Dynamic inventory** ([`ansible/inventory/aws_ec2.yml`](./ansible/inventory/aws_ec2.yml)): discovers running EC2 instances in `ap-south-1` matching tags `Project=aws-terraform-lab`, `Environment=p1`, and `Phase=P1`, connects via `amazon.aws.aws_ssm` using `instance_id` as `ansible_host` (`use_deprecated_tags: false`).
- **Connection variables** ([`ansible/inventory/group_vars/all.yml`](./ansible/inventory/group_vars/all.yml)): configures `ansible_connection: amazon.aws.aws_ssm`, region `ap-south-1`, `AES256` bucket SSE, `ansible_python_interpreter: /usr/bin/python3`, and reads the transfer bucket name from the `ANSIBLE_SSM_BUCKET` environment variable.

The playbook [`ansible/playbooks/configure-ec2.yml`](./ansible/playbooks/configure-ec2.yml) runs with `become: true` and performs:

1. Installs `git`, `jq`, and `nginx` via `ansible.builtin.dnf`.
2. Creates the `appuser` user with shell `/sbin/nologin`.
3. Writes `Hello from aws-terraform-lab\n` to `/usr/share/nginx/html/index.html` (`0644`).
4. Starts and enables the `nginx` service.
5. Verifies `http://localhost` responds successfully via `ansible.builtin.uri`.

## Access

No SSH port (`22`) is opened on the instance security group. Remote access uses **AWS Systems Manager Session Manager** for both interactive shells and Ansible execution.

After `terraform apply`, start an interactive session with the generated output command:

```bash
aws ssm start-session --target <instance-id> --region ap-south-1
```

## Deployment Workflow

### 1. Verify AWS credentials and required tools

```bash
aws sts get-caller-identity
terraform version
ansible --version
session-manager-plugin --version
```

### 2. Provision infrastructure with Terraform

```bash
cd 01-basic-vm/terraform
terraform init
terraform validate
terraform plan -out=p1.tfplan
terraform apply p1.tfplan
```

(Optional) Create a local `terraform.tfvars` file to override defaults in `variables.tf`; it is ignored by Git.

### 3. Verify Systems Manager registration

Wait until the instance reports `Online`:

```bash
aws ssm describe-instance-information \
  --region ap-south-1 \
  --query "InstanceInformationList[?InstanceId=='$(terraform output -raw instance_id)'].{Id:InstanceId,PingStatus:PingStatus}" \
  --output table
```

### 4. Configure the instance with Ansible

```bash
cd ../ansible
ansible-galaxy collection install -r requirements.yml

export ANSIBLE_SSM_BUCKET="$(terraform -chdir=../terraform output -raw ansible_s3_bucket_name)"

ansible-inventory --graph
ansible-playbook playbooks/configure-ec2.yml
```

> **Note:** If you override `aws_region`, `project_name`, or `environment` in Terraform, update the corresponding filters and region in [`ansible/inventory/aws_ec2.yml`](./ansible/inventory/aws_ec2.yml) and [`ansible/inventory/group_vars/all.yml`](./ansible/inventory/group_vars/all.yml).

### 5. Verify the web server

The playbook checks `http://localhost` from the instance. Because the security group is outbound-only, you can also verify manually inside an SSM session:

```bash
curl -sS http://localhost
```

### 6. Clean up temporary AWS resources

```bash
cd ../terraform
terraform destroy
```

The S3 transfer bucket sets `force_destroy = true` and a 1-day lifecycle expiration rule so cleanup completes without leftover transfer objects.

## Verification Criteria

- [ ] EC2 instance reaches `running` state.
- [ ] Instance registers as `Online` in AWS Systems Manager.
- [ ] Ansible dynamic inventory discovers the instance.
- [ ] `configure-ec2.yml` playbook completes without errors (and is idempotent on re-run).
- [ ] Nginx serves `Hello from aws-terraform-lab` on `http://localhost`.
- [ ] `terraform destroy` completes cleanly.
- [ ] No unintended AWS resources remain (EC2, EBS, security group, IAM role/profile, S3 bucket).

## Cost Management

Run the instance only during the lab exercise and destroy it when finished. Before applying, review:

- EC2 `t3.micro` pricing in `ap-south-1` and applicable Free Tier allowances.
- Encrypted `gp3` EBS root volume charges (8 GiB default).
- Public IPv4 address charges (enabled via `associate_public_ip_address = true`).
- Minimal S3 request/storage charges for the temporary Ansible SSM transfer bucket (objects expire after 1 day).

## Screenshots

Captured screenshots for Phase 01 are stored in [`docs/screenshots/01-basic-vm/`](../docs/screenshots/01-basic-vm/):

- `screenshot-2026-12-23_16-32-38-alacritty.png`
- `screenshot-2026-12-23_16-42-35-firefox-developer-editio.png`
- `screenshot-2026-12-23_16-43-05-firefox-developer-editio.png`
- `screenshot-2026-12-23_16-43-30-firefox-developer-editio.png`
- `screenshot-2026-12-27_02-29-20-alacritty.png`
- `screenshot-2026-12-27_02-31-00-alacritty.png`
- `screenshot-2026-12-27_02-31-30-alacritty.png`
- `screenshot-2026-12-27_02-32-41-firefox-developer-editio.png`

## Next Phase

Continue with [Phase 02 — Terraform Modules and Ansible Roles](../02-terraform-modules/README.md).


