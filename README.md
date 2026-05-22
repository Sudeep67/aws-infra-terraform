# aws-infra-terraform

Production-grade AWS infrastructure provisioned entirely with Terraform.  
Demonstrates VPC design, EC2 with IAM roles, S3 with encryption, security groups, and modular IaC practices — following AWS Well-Architected Framework principles.

---

## Architecture

```
                        ┌──────────────────────────────────────────┐
                        │              AWS Region (us-east-1)      │
                        │                                          │
                        │  ┌────────────────────────────────────┐  │
                        │  │           VPC 10.0.0.0/16          │  │
                        │  │                                    │  │
                        │  │  ┌──────────────┐ ┌────────────┐  │  │
                        │  │  │ Public Subnet│ │Public Sub 2│  │  │
                        │  │  │ 10.0.1.0/24  │ │10.0.2.0/24 │  │  │
                        │  │  │  ┌────────┐  │ │            │  │  │
                        │  │  │  │  EC2   │  │ │            │  │  │
                        │  │  │  │App Srv │  │ │            │  │  │
                        │  │  │  └────┬───┘  │ │            │  │  │
                        │  │  └───────┼──────┘ └────────────┘  │  │
                        │  │          │                         │  │
                        │  │  ┌───────┼──────────────────────┐  │  │
                        │  │  │ Private Subnets (RDS/future) │  │  │
                        │  │  └──────────────────────────────┘  │  │
                        │  └────────────────────────────────────┘  │
                        │                                          │
                        │  ┌──────────┐  ┌──────────────────────┐  │
                        │  │    S3    │  │     IAM Role +       │  │
                        │  │  Assets  │  │   Instance Profile   │  │
                        │  └──────────┘  └──────────────────────┘  │
                        └──────────────────────────────────────────┘
                                         │
                                  Internet Gateway
                                         │
                                      Internet
```

---

## Resources Provisioned

| Resource | Details |
|---|---|
| VPC | Custom CIDR, DNS enabled |
| Public Subnets | 2x across AZs, auto-assign public IP |
| Private Subnets | 2x across AZs for future DB/backend use |
| Internet Gateway | Attached to VPC |
| Route Tables | Public route to IGW |
| Security Group | HTTP/HTTPS/SSH with CIDR control |
| EC2 Instance | Amazon Linux 2023, gp3 encrypted volume, bootstrapped with Docker |
| S3 Bucket | Versioning enabled, AES-256 encryption, public access blocked |
| IAM Role | EC2 role with least-privilege S3 access |
| IAM Instance Profile | Attached to EC2 |

---

## Project Structure

```
aws-infra-terraform/
├── main.tf              # All core resources
├── variables.tf         # Input variable definitions
├── outputs.tf           # Output values
├── example.tfvars       # Sample variable values
├── .gitignore           # Excludes state files and secrets
└── scripts/
    └── userdata.sh      # EC2 bootstrap script (Docker, tools)
```

---

## Quick Start

### Prerequisites
- [Terraform >= 1.5](https://developer.hashicorp.com/terraform/install)
- AWS CLI configured (`aws configure`)
- An existing EC2 Key Pair in your target region

### Deploy

```bash
# Clone
git clone https://github.com/Sudeep67/aws-infra-terraform.git
cd aws-infra-terraform

# Initialise providers
terraform init

# Preview changes
terraform plan -var="key_pair_name=your-key-name"

# Apply
terraform apply -var="key_pair_name=your-key-name"
```

### Destroy

```bash
terraform destroy -var="key_pair_name=your-key-name"
```

---

## Security Decisions

- **Encrypted EBS volume** — root volume uses gp3 with encryption at rest
- **S3 public access blocked** — all four public access block settings enabled
- **S3 server-side encryption** — AES-256 applied by default
- **Least-privilege IAM** — EC2 role only has access to its own S3 bucket
- **SSH CIDR control** — `ssh_allowed_cidr` variable; restrict to your IP in production
- **No hardcoded credentials** — all auth via IAM instance profile

---

## Customisation

Edit `example.tfvars` and pass with `-var-file`:

```hcl
aws_region       = "ap-south-1"
project_name     = "my-project"
instance_type    = "t3.small"
key_pair_name    = "my-keypair"
ssh_allowed_cidr = "203.0.113.0/32"   # your IP only
```

---

## Author

**Sudeep Kumar Behera** — DevOps Engineer  
[LinkedIn](https://linkedin.com/in/sudeepkumar-behera) · [GitHub](https://github.com/Sudeep67)
