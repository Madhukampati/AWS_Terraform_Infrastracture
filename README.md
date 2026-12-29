# AWS Terraform Infrastructure

Terraform configuration for provisioning a lab/practice AWS environment in **`ap-south-1` (Mumbai)**, including a VPC, public and private subnets, networking components, security group, three Ubuntu EC2 instances (`master-node`, `worker-node-1`, `worker-node-2`), and a versioned S3 bucket. State is stored remotely in S3 with native S3 state locking.

## Architecture Overview

```mermaid
flowchart TD
    IGW["Internet Gateway (IAC-IGW)"] --> RT["Route Table (IAC-RT)<br/>0.0.0.0/0 -> IGW"]
    subgraph VPC["VPC (IAC-VPC) - 10.0.0.0/16"]
        RT --> PubSub["Public Subnet (IAC-subnet)<br/>10.0.1.0/24 (ap-south-1a)"]
        PrivSub["Private Subnet (IAC-Private-subnet)<br/>10.0.2.0/24 (ap-south-1b)"]
        PubSub --> SG["Security Group (IAC-SG)"]
        SG --> EC2["3x EC2 t3.small (Ubuntu 24.04)<br/>master-node, worker-node-1, worker-node-2"]
    end
    S3["S3 Bucket (IAC-S3-bucket)<br/>Versioning Enabled"]
```

## Resources Provisioned

| Resource | Name / Config | Details |
| :--- | :--- | :--- |
| `aws_vpc.IAC-VPC` | `Terraform-VPC` | CIDR from `var.cidr_block` (`10.0.0.0/16`), tagged with `local.common_tags` |
| `aws_subnet.IAC-subnet` | `Terraform-public-subnet` | Public subnet `var.public_subnet_cidr[0]` (`10.0.1.0/24`) in `ap-south-1a` |
| `aws_subnet.IAC-Private-subnet` | `IAC-private-subnet` | Private subnet `var.private_subnet_cidr` (`10.0.2.0/24`) in `ap-south-1b` |
| `aws_internet_gateway.IAC-IGW` | `Terraform-IGW` | Attached to `IAC-VPC` |
| `aws_route_table.IAC-RT` | `Terraform-RT` | Default route `0.0.0.0/0` to `IAC-IGW`, associated with public subnet |
| `aws_security_group.IAC-SG` | `Terraform-sg` | Ingress rules for ports 22, 80, and all traffic (`-1`) from `0.0.0.0/0`; all egress allowed |
| `aws_instance.IAC-EC2` | `count = 3` | `t3.small`, Ubuntu 24.04 AMI, public IP enabled, key pair `mumbai`, tagged via `local.K8s_node` (`master-node`, `worker-node-1`, `worker-node-2`), bootstrapped with `user-data.sh` |
| `aws_s3_bucket.IAC-S3-bucket` | `s3-bucket-terraform-iacs` | S3 bucket with versioning enabled (`aws_s3_bucket_versioning.IAC_Bucket_versioning`) |

## Project Structure

```text
.
├── provider.tf          # AWS provider configuration (ap-south-1)
├── remote.tf            # S3 remote backend with native state locking (use_lockfile = true)
├── varaible.tf          # Input variable declarations
├── terraform.tfvars     # Input variable values (CIDRs and AZs)
├── locals.tf            # Common tags, workspace instance types, and K8s node names
├── data.tf              # Data sources for Amazon Linux 2023 and Ubuntu 24.04 AMIs
├── main.tf              # VPC, subnets, IGW, route table, SG, EC2 instances, S3 bucket
├── output.tf            # Output values (IDs, EC2 IPs, S3 details, workspace)
├── user-data.sh         # EC2 bootstrap script (Docker + AWS CLI v2; Jenkins commented out)
└── .gitignore           # Excludes .terraform/, *.tfstate*, keys, and local artifacts
```

## EC2 Bootstrap (`user-data.sh`)

Runs automatically on first boot via cloud-init:
- **Installed & enabled:** Docker (`docker.io`, `ubuntu` added to `docker` group) and AWS CLI v2 (`x86_64`).
- **Optional (currently commented out):** Jenkins LTS installation using OpenJDK 21 and the official 2026 Jenkins signing key (`jenkins.io-2026.key`).

Wait for cloud-init to finish after SSHing into a newly created instance before checking installed tools:

```bash
cloud-init status --wait && docker --version && aws --version
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) (v1.10+ for S3 native `use_lockfile = true` locking)
- AWS CLI configured with credentials having permissions for VPC, EC2, and S3 in `ap-south-1`
- An existing EC2 key pair named `mumbai` in `ap-south-1`
- Pre-existing S3 backend bucket: `bucket-terraform-iac-ansible` (in `ap-south-1`)
- Globally unique name for `aws_s3_bucket.IAC-S3-bucket` (change `s3-bucket-terraform-iacs` if already taken)

## Usage

```bash
# Initialize provider and S3 remote backend
terraform init

# Preview planned changes
terraform plan

# Provision infrastructure
terraform apply

# View outputs (EC2 public IPs, IDs, VPC, S3, workspace)
terraform output

# Destroy all resources
terraform destroy
```

### Workspaces

`locals.tf` defines a workspace-to-instance-type lookup (`dev` → `t2.micro`, `test` → `t2.small`, `prod` → `t2.medium`), and `output.tf` exposes `current_workspace`:

```bash
terraform workspace new dev
terraform workspace list
```

### Recovering from a Stale State Lock

If an interrupted `apply`/`destroy` leaves a lock file behind in S3 (`412 PreconditionFailed`):

```bash
terraform force-unlock <LOCK_ID>
```

## Outputs

| Output | Description |
| :--- | :--- |
| `vpc_id` | ID of the VPC |
| `subnet_id` | ID of the public subnet |
| `igw_id` | ID of the Internet Gateway |
| `route_table_id` | ID of the route table |
| `security_group_id` | ID of the security group |
| `ec2_public_ips` | List of public IP addresses for the 3 EC2 instances |
| `ec2_instance_ids` | List of instance IDs for the 3 EC2 instances |
| `aws_s3_bucket_id` | Name/ID of the S3 bucket |
| `aws_s3_bucket_versioning` | ID of the S3 bucket versioning resource |
| `Project_Name` | Project name from `local.common_tags` |
| `current_workspace` | Active Terraform workspace |

## Notes

- **Security:** `aws_security_group.IAC-SG` opens all inbound ports (`protocol = "-1"`) to `0.0.0.0/0` for lab/practice convenience. Restrict ingress rules to specific ports and IP ranges before using outside a sandbox.
- **Ubuntu AMI owner:** In `data.tf`, `data.aws_ami.ubuntu` currently sets `owners = ["amazon"]`. For official Ubuntu images, Canonical's AWS account ID is `099720109477`.
- **Minor typo in `terraform.tfvars`:** The second element of `public_subnet_az` is `"ap-soth-1b"` (currently unused since only index `[0]` is referenced).
- **State files:** Local `.tfstate` files and `.terraform/` are excluded via `.gitignore` and should never be committed to Git.
