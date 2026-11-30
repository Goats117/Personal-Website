# Nick Faircloth — Cloud & DevOps Portfolio (AWS + Terraform)

A cost-optimized, Infrastructure-as-Code (IaC) personal portfolio and 1-page resume website hosted on AWS at **[nickfaircloth.dev](https://nickfaircloth.dev)** using **Terraform**, **S3 (Origin Access Control)**, **CloudFront**, **ACM**, and **keyless GitHub Actions OIDC** deployments.

---

## Architecture

```mermaid
flowchart LR
    Dev["Push to main (site/)"] --> GHA["GitHub Actions (OIDC)"]
    GHA -->|"aws s3 sync"| S3Site["Private S3 Bucket (Site Origin)"]
    GHA -->|"CreateInvalidation"| CF["Amazon CloudFront (OAC + HTTPS)"]
    TF["Terraform (Local / Team)"] -->|"use_lockfile = true"| S3State["Private S3 State Bucket"]
    S3Site -->|"OAC SigV4"| CF
    CF -->|"PriceClass_100 + Security Headers"| User["Visitor Browser"]
```

### Key Engineering Highlights
* **Zero-Trust Origin:** The S3 site bucket blocks all public access (`block_public_acls`, `block_public_policy`, `ignore_public_acls`, `restrict_public_buckets`) and only allows `s3:GetObject` from CloudFront via **Origin Access Control (OAC)**.
* **Team-Ready Remote State:** Terraform state lives in an encrypted, versioned S3 bucket (`infra/bootstrap/`) using **native S3 state locking (`use_lockfile = true`)**.
* **Keyless CI/CD:** GitHub Actions authenticates to AWS via **OIDC** (`sts:AssumeRoleWithWebIdentity`) scoped to `refs/heads/main`—no long-lived IAM access keys stored in GitHub Secrets.
* **Privacy-First 1-Page Resume:** Includes a dedicated web resume (`site/resume.html`) with a dark/light mode toggle, `@media print` 1-page US Letter layout, and a downloadable PDF (`site/assets/Nick-Faircloth-Resume.pdf`) with personal phone and street address omitted from public hosting.

---

## Repository Structure

```text
Personal-Website/
├── site/                          # Static frontend (no build step required)
│   ├── index.html                 # Portfolio landing page
│   ├── resume.html                # Dedicated 1-page print-ready resume
│   ├── styles.css                 # Themeable CSS (dark/light mode + @media print)
│   ├── app.js                     # Theme persistence & mobile navigation
│   ├── assets/
│   │   └── Nick-Faircloth-Resume.pdf
│   └── images/                    # Optimized SVG/PNG icons
├── infra/                         # Main Terraform stack
│   ├── bootstrap/                 # One-time S3 remote state bucket setup
│   ├── versions.tf                # Terraform >= 1.10 & S3 backend (use_lockfile)
│   ├── providers.tf               # AWS provider & default tags
│   ├── variables.tf               # Configurable inputs (custom domain optional)
│   ├── s3.tf                      # Private S3 origin + CloudFront OAC policy
│   ├── cloudfront.tf              # CloudFront distribution + security headers
│   ├── oidc.tf                    # GitHub Actions OIDC provider & IAM role
│   ├── outputs.tf                 # Live URL, bucket name, distribution ID, role ARN
│   ├── backend.hcl.example
│   └── terraform.tfvars.example
└── .github/workflows/
    └── deploy.yml                 # OIDC S3 sync + CloudFront cache invalidation
    └── terraform-drift.yml        # Locked fmt/validate + weekly drift check

---

## Determinism & Drift Prevention

Infrastructure drift happens when live AWS resources are modified outside Terraform (e.g., manual console edits), causing production to diverge from code. This repository enforces **determinism** and **drift detection** using four practices:

1. **Multi-Platform Provider Lockfiles (`.terraform.lock.hcl`):** Both `infra/.terraform.lock.hcl` and `infra/bootstrap/.terraform.lock.hcl` are committed with `windows_386` and `linux_amd64` checksums, and CI runs `terraform init -lockfile=readonly` so every environment uses the exact same provider binary.
2. **Remote State + Native S3 Locking:** State is stored in a versioned, encrypted S3 bucket with `use_lockfile = true`, preventing concurrent applies from corrupting or diverging state.
3. **Read-Only Scheduled Drift Detection:** [.github/workflows/terraform-drift.yml](.github/workflows/terraform-drift.yml) runs `terraform fmt -check`, `terraform validate`, and a weekly `terraform plan -detailed-exitcode` using a dedicated **read-only** OIDC role (`github_drift_role_arn`). Exit code `0` confirms zero drift; exit code `2` fails the workflow and alerts on out-of-band changes.
4. **No ClickOps:** All infrastructure changes are made in `infra/*.tf` and reviewed via pull request.

> **FinOps Note:** Scheduled `terraform plan` calls are read-only AWS API requests (\$0) and GitHub Actions minutes are free for public repositories—giving continuous drift visibility at **\$0/month**.
```

---

## Cost-Optimization Decisions (FinOps Trade-Offs)

Every cost cut made in this architecture is intentional and documented below, along with when you would reverse it in a higher-traffic or enterprise environment.

| Decision | Standard / Enterprise Alternative | Cost-Optimized Cut | Est. Savings | Why This Cut Was Made |
| :--- | :--- | :--- | :--- | :--- |
| **Static Hosting vs. Compute** | EC2, ECS Fargate, or Lightsail | **S3 + CloudFront** | ~\$3.50–\$15+/mo | A portfolio site has no server-side state. S3 + CloudFront eliminates idle compute and stays within the AWS Free Tier (1 TB/mo data transfer out + 10M HTTP/S requests/mo on CloudFront). |
| **No AWS WAF** | AWS WAF Web ACL attached to CloudFront | **AWS Shield Standard (\$0) + S3 OAC + CloudFront Response Headers Policy** | ~\$5.00+/mo | WAF carries a \$5/mo base fee plus \$1/rule. For a static site with no database, API, or login surface, OAC + HTTPS + security headers (`HSTS`, `X-Frame-Options`, `nosniff`) provide strong baseline protection at \$0. *(Re-enable WAF if adding dynamic APIs or experiencing L7 abuse.)* |
| **CloudFront Price Class** | `PriceClass_All` (global edge network) | **`PriceClass_100`** (US, Canada, Europe) | Variable (lower per-GB egress) | Avoids higher data-transfer rates in South America, Asia-Pacific, and Middle East edge locations while keeping low latency for North American/European recruiters. |
| **External DNS (Cloudflare) vs. Route 53** | Route 53 Hosted Zone (\$0.50/mo + queries) | **Cloudflare Registrar/DNS (\$0/mo DNS) + Free AWS ACM TLS** | \$0.50/mo (\$6/yr) | Route 53 charges \$0.50/mo per hosted zone. Using Cloudflare’s free DNS (with CNAME flattening, DNS-only) to point `nickfaircloth.dev` to CloudFront + a free ACM cert in `us-east-1` keeps monthly DNS cost at \$0 while Terraform still manages the CloudFront alias and TLS attachment. |
| **S3 Native State Locking** | S3 backend + DynamoDB lock table | **Terraform `use_lockfile = true`** | Simplifies stack (\$0/mo) | Terraform >= 1.10 supports native `.tflock` files directly in S3, removing the need to provision and manage a separate DynamoDB table. |
| **Unbounded Access Logging Disabled** | CloudFront + S3 access logs retained indefinitely | **Access logs disabled; 90-day lifecycle on state versions** | Prevents silent S3 growth | Unmanaged access logs accumulate S3 storage costs over months. State bucket noncurrent versions expire after 90 days and incomplete multipart uploads abort after 7 days. *(Enable CloudFront logs with a 30-day S3 expiration rule if traffic analytics are needed.)* |
| **GitHub Actions OIDC vs. CodePipeline** | AWS CodePipeline (\$1/mo per active pipeline) + CodeBuild | **GitHub Actions (public repo) + AWS OIDC** | ~\$1.00+/mo | GitHub Actions is free for public repositories, and OIDC eliminates static AWS IAM user keys. |
| **Zero-Build Frontend** | Heavy SPA framework / SSR server | **Vanilla HTML, CSS, and JS** | \$0 runtime & smaller payload | No Node runtime, no SSR compute, and tiny asset sizes mean faster loads and fewer S3/CloudFront bytes transferred. |

---

## Deployment Guide

### Prerequisites
* [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.10.0`
* [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) authenticated to your AWS account

### 1. Bootstrap the Remote State Bucket (One-Time)
```bash
cd infra/bootstrap
terraform init
terraform apply
```
Note the `tfstate_bucket_name` output.

### 2. Provision the Portfolio Infrastructure
```bash
cd ../
cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars
# Update backend.hcl with your bootstrap bucket name
# Update terraform.tfvars if you want to customize project_name or github_repo

terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```
Note the outputs: `website_url`, `site_bucket_name`, `cloudfront_distribution_id`, and `github_actions_role_arn`.

### 3. Configure GitHub Actions CI/CD
In your GitHub repository (**Settings → Secrets and variables → Actions**):
* **Secrets:**
  * `AWS_DEPLOY_ROLE_ARN` = `<github_actions_role_arn>`
  * `AWS_DRIFT_ROLE_ARN` = `<github_drift_role_arn>` (read-only role for drift checks)
* **Variables:**
  * `S3_SITE_BUCKET` = `<site_bucket_name>`
  * `CLOUDFRONT_DISTRIBUTION_ID` = `<cloudfront_distribution_id>`
  * `TF_STATE_BUCKET` = `<tfstate_bucket_name>` (enables scheduled drift detection)
  * `AWS_REGION` = `us-east-1`

Any push to `main` that modifies `site/` will automatically sync assets to S3 (with long cache headers for static files and short cache headers for HTML) and invalidate CloudFront.

---

## Local Preview
From the repository root:
```bash
python -m http.server 8080 --directory site
```
Then open `http://localhost:8080` in your browser.
