# Phase 02 — Terraform Modules and Ansible Roles

> **Status:** 🚧 In progress — Terraform modules, S3 transfer bucket, and Ansible roles are implemented and ready for end-to-end verification.

## Objective

Refactor the Phase 01 single-instance EC2 lab into reusable **Terraform modules** and **Ansible roles**, keeping zero inbound SSH access (outbound-only security group + AWS Systems Manager), dynamic EC2 inventory, and clean teardown.

## What Changed From Phase 01

| Area | Phase 01 (`01-basic-vm`) | Phase 02 (`02-terraform-modules`) |
| --- | --- | --- |
| Terraform layout | Flat `.tf` files in `terraform/` | Local modules: `networking`, `security`, `compute` + root `main.tf` and `s3.tf` |
| Input validation | `root_volume_size_gb >= 8` | `name_prefix` regex (`^[a-z0-9-]{3,30}$`) and `instance_type` allowlist (`t3.micro`, `t3.small`) |
| Environment tags | `Environment = "p1"`, `Phase = "P1"` | `Environment = "p2"`, `Phase = "P2"` |
| Ansible layout | Single playbook `configure-ec2.yml` | Role-based playbook `site.yml` with `common`, `packages`, `webserver` |
| Templating | Static content string | Jinja2 templates (`index.html.j2`, `health.conf.j2`) |
| Service verification | `GET http://localhost` | `GET http://localhost/health` (returns `200 "ok\n"`) after `meta: flush_handlers` |

## Directory Structure

```text
02-terraform-modules/
├── README.md
├── ansible/
│   ├── ansible.cfg
│   ├── requirements.yml
│   ├── inventory/
│   │   ├── aws_ec2.yml
│   │   └── group_vars/
│   │       └── all.yml
│   ├── playbooks/
│   │   └── site.yml
│   └── roles/
│       ├── common/
│       │   ├── defaults/main.yml
│       │   └── tasks/main.yml
│       ├── packages/
│       │   ├── defaults/main.yml
│       │   └── tasks/main.yml
│       └── webserver/
│           ├── defaults/main.yml
│           ├── handlers/main.yml
│           ├── tasks/main.yml
│           └── templates/
│               ├── health.conf.j2
│               └── index.html.j2
└── terraform/
    ├── main.tf
    ├── s3.tf
    ├── versions.tf
    └── modules/
        ├── compute/
        │   ├── main.tf
        │   ├── outputs.tf
        │   └── variable.tf
        ├── networking/
        │   ├── main.tf
        │   └── output.tf
        └── security/
            ├── main.tf
            ├── outputs.tf
            └── variables.tf
```

> **Note:** Local files such as `terraform.tfvars`, `*.tfstate*`, and `*.tfplan` are gitignored and not committed to the repository.

## Infrastructure (Terraform)

Provider requirements in [`terraform/versions.tf`](./terraform/versions.tf):

- Terraform: `>= 1.6.0, < 2.0.0`
- `hashicorp/aws`: `>= 5.0, < 7.0`

Root configuration in [`terraform/main.tf`](./terraform/main.tf) targets `ap-south-1`, sets `default_tags` (`Project = "aws-terraform-lab"`, `Environment = "p2"`, `Phase = "P2"`, `ManagedBy = "Terraform"`), and wires the three local modules with `name_prefix = "aws-terraform-lab-p2"`.

### Modules & Root Resources

| Path | Resources / Data Sources | Inputs | Outputs |
| --- | --- | --- | --- |
| [`modules/networking`](./terraform/modules/networking/) | `data.aws_vpc.default`, `data.aws_subnets.default` (`default-for-az = true`) | — | `vpc_id`, `subnet_id` (`sort(...)[0]`) |
| [`modules/security`](./terraform/modules/security/) | Outbound-only `aws_security_group.ec2`, IAM role `ec2_ssm`, `AmazonSSMManagedInstanceCore` attachment, `aws_iam_instance_profile.ec2_ssm` | `name_prefix` (regex `^[a-z0-9-]{3,30}$`), `vpc_id` | `security_group_id`, `instance_profile_name` (with `depends_on` on policy attachment) |
| [`modules/compute`](./terraform/modules/compute/) | `data.aws_ssm_parameter.al2023`, `aws_instance.this` (public IP, encrypted 8 GiB `gp3` root volume, IMDSv2 `http_tokens = "required"`, `cpu_credits = "standard"`) | `name_prefix`, `subnet_id`, `security_group_id`, `instance_profile_name`, `instance_type` (default `"t3.micro"`, allowed: `"t3.micro"`, `"t3.small"`) | `instance_id` |
| [`s3.tf`](./terraform/s3.tf) | `aws_s3_bucket.ansible_transfer` (`aws-terraform-lab-p2-ansible-<account_id>-ap-south-1`, `force_destroy = true`), public access block, `AES256` SSE, 1-day lifecycle expiration (`expire-leftovers`) | — | `ansible_s3_bucket_name` |

### Root Outputs

- `instance_id` — EC2 instance ID from `module.compute`
- `vpc_id` — Default VPC ID from `module.networking`
- `subnet_id` — Selected default subnet ID from `module.networking`
- `ansible_s3_bucket_name` — S3 bucket used for Ansible SSM file transfers (from `s3.tf`)

## Configuration Management (Ansible)

- **Collection requirement** ([`ansible/requirements.yml`](./ansible/requirements.yml)): `amazon.aws` (`>=10.0.0,<13.0.0`).
- **Configuration** ([`ansible/ansible.cfg`](./ansible/ansible.cfg)): sets `roles_path = ./roles`, `inventory = ./inventory/aws_ec2.yml`, `host_key_checking = False`, `timeout = 60`, `interpreter_python = auto_silent`, and `enable_plugins = amazon.aws.aws_ec2`.
- **Dynamic inventory** ([`ansible/inventory/aws_ec2.yml`](./ansible/inventory/aws_ec2.yml)): discovers running instances in `ap-south-1` matching `Project=aws-terraform-lab`, `Environment=p2`, and `Phase=P2`, connecting via `amazon.aws.aws_ssm` with `instance_id` as `ansible_host` (`use_deprecated_tags: false`).
- **Connection variables** ([`ansible/inventory/group_vars/all.yml`](./ansible/inventory/group_vars/all.yml)): configures `ansible_connection: amazon.aws.aws_ssm`, region `ap-south-1`, `AES256` SSE mode, `ansible_python_interpreter: /usr/bin/python3`, and reads the transfer bucket name from `ANSIBLE_SSM_BUCKET`.

### Playbook & Roles

[`ansible/playbooks/site.yml`](./ansible/playbooks/site.yml) runs with `become: true` and applies three roles in order:

| Role | Defaults | Behavior |
| --- | --- | --- |
| [`common`](./ansible/roles/common/) | `common_app_user: appuser` | Creates the application user with shell `/sbin/nologin` |
| [`packages`](./ansible/roles/packages/) | `packages_list: [git, jq]` | Installs baseline system packages via `ansible.builtin.dnf` |
| [`webserver`](./ansible/roles/webserver/) | `webserver_message: Hello from aws-terraform-lab P2` | Installs `nginx`, renders `index.html.j2` (`{{ webserver_message }} ({{ inventory_hostname }})`) to `/usr/share/nginx/html/index.html` and `health.conf.j2` (`location = /health { return 200 "ok\n"; }`) to `/etc/nginx/default.d/health.conf` (notifying `Reload nginx`), starts and enables `nginx`, flushes handlers (`meta: flush_handlers`), and verifies `http://localhost/health` |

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
cd 02-terraform-modules/terraform
terraform init
terraform validate
terraform plan -out=p2.tfplan
terraform apply p2.tfplan
```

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
ansible-playbook playbooks/site.yml
```

### 5. Verify interactively over SSM

Because the security group is outbound-only, connect with Session Manager to check both `/` and `/health`:

```bash
aws ssm start-session \
  --target "$(terraform -chdir=../terraform output -raw instance_id)" \
  --region ap-south-1

curl -sS http://localhost
# Hello from aws-terraform-lab P2 (<instance-id>)

curl -sS http://localhost/health
# ok
```

### 6. Clean up temporary AWS resources

```bash
cd ../terraform
terraform destroy
```

## Verification Criteria

- [ ] `terraform init` and `terraform validate` succeed across all local modules.
- [ ] Module input validations reject invalid `name_prefix` values and disallowed `instance_type` values.
- [ ] EC2 instance reaches `running` state and registers as `Online` in Systems Manager.
- [ ] Dynamic inventory discovers only the `P2` instance.
- [ ] `playbooks/site.yml` executes `common`, `packages`, and `webserver` roles cleanly (and is idempotent on re-run).
- [ ] Nginx serves `Hello from aws-terraform-lab P2 (<instance-id>)` on `/` and `ok` on `/health`.
- [ ] `terraform destroy` removes all Phase 02 resources cleanly.

## Cost Management

- The `compute` module restricts `instance_type` to `t3.micro` (default) or `t3.small` to keep lab costs predictable.
- `credit_specification` uses `standard` CPU credits to avoid unlimited burst charges.
- Run the instance only during the lab exercise and destroy it when finished to stop EC2, `gp3` EBS, and public IPv4 billing.
- The temporary S3 transfer bucket sets `force_destroy = true` and expires objects after 1 day.

## Architecture Reference

See [`docs/architecture/README.md`](../docs/architecture/README.md) for the Phase 02 module and role flow diagram.

## Screenshots

Captured screenshots for Phase 02 are stored in [`docs/screenshots/02-terraform-modules/`](../docs/screenshots/02-terraform-modules/):

- `screenshot-2026-12-27_20-20-17-alacritty.png`
- `screenshot-2026-12-27_20-20-34-alacritty.png`
- `screenshot-2026-12-27_21-07-14-alacritty.png`
- `screenshot-2026-12-27_23-51-54-alacritty.png`
- `screenshot-2026-12-27_23-54-29-alacritty.png`
- `screenshot-2026-12-28_00-00-27-firefox-developer-editio.png`
- `screenshot-2026-12-28_00-01-08-firefox-developer-editio.png`
- `screenshot-2026-12-28_00-01-26-alacritty.png`
- `screenshot-2026-12-28_00-02-27-alacritty.png`
- `screenshot-2026-12-28_00-04-25-alacritty.png`

