# frontend-website-aws-infra-starter-kit

Terraform starter kit for hosting a static/SPA frontend on AWS. CloudFront + S3, deployed via GitHub Actions with OIDC (no long-lived AWS keys).

## Architecture

- **S3** — private bucket for static assets, accessible only via CloudFront OAC
- **CloudFront** — CDN with HTTPS redirect and SPA routing support (404/403 → `index.html`)
- **Terraform state** — S3 bucket (provisioned by `bootstrap`)
- **CI auth** — GitHub OIDC → IAM role (no long-lived keys)

## Usage

### 1. Bootstrap (run once per AWS account / project)

Creates the Terraform state bucket and the IAM role that GitHub Actions will use to run `terraform plan/apply`.

```bash
cd bootstrap
terraform init
terraform apply \
  -var="project_name=YOUR_PROJECT_NAME" \
  -var="aws_region=YOUR_REGION" \
  -var="github_org=YOUR_GITHUB_ORG" \
  -var="github_repo=YOUR_INFRA_REPO_NAME" \
  -var="create_oidc_provider=true"   # set false if OIDC provider already exists
```

Note the outputs — you will need them next:
- `terraform_state_bucket` → GitHub Actions **variable** `TF_STATE_BUCKET`
- `github_actions_role_arn` → GitHub Actions **secret** `AWS_ROLE_ARN`

Keep `bootstrap/terraform.tfstate` safe, or move it to the state bucket manually after the first apply.

> If you already have a GitHub OIDC provider in the account (from another project), set `create_oidc_provider=false` (the default).

### 2. Configure GitHub Actions variables and secrets

In the infra repo settings → *Secrets and variables → Actions*:

| Kind | Name | Value |
|---|---|---|
| Variable | `TF_STATE_BUCKET` | output from bootstrap |
| Variable | `TF_PROJECT_NAME` | e.g. `my-project` |
| Variable | `TF_FRONTEND_ORG` | GitHub org/user that owns the frontend repo |
| Variable | `TF_FRONTEND_REPO` | frontend repo name |
| Variable | `TF_FRONTEND_BRANCH` | deploy branch (e.g. `main`) |
| Secret | `AWS_ROLE_ARN` | output from bootstrap |

### 3. Deploy the infra

Push to `main` (or open a PR to preview the plan). On merge, `terraform apply` runs automatically.

After the first apply, note the infra outputs:
- `cloudfront_domain` — your app URL
- `website_bucket` — S3 bucket to upload build artifacts to
- `cloudfront_distribution_id` — needed for cache invalidation
- `frontend_deploy_role_arn` → set as `AWS_ROLE_ARN` secret **in the frontend repo**

### 4. Wire up the frontend repo

The infra creates a scoped IAM role that only the frontend repo's deploy branch can assume. In the frontend repo's GitHub Actions workflow:

```yaml
- uses: aws-actions/configure-aws-credentials@v4
  with:
    role-to-assume: ${{ secrets.AWS_ROLE_ARN }}   # frontend_deploy_role_arn output
    aws-region: ap-southeast-2

- name: Deploy
  run: |
    aws s3 sync ./dist s3://YOUR_WEBSITE_BUCKET --delete
    aws cloudfront create-invalidation \
      --distribution-id YOUR_DISTRIBUTION_ID \
      --paths "/*"
```

## Local development

```bash
cd infra
terraform init -backend-config="bucket=YOUR_STATE_BUCKET"
terraform plan \
  -var="project_name=YOUR_PROJECT_NAME" \
  -var="github_frontend_org=YOUR_FRONTEND_ORG" \
  -var="github_frontend_repo=YOUR_FRONTEND_REPO"
```

## CI/CD summary

| Event | Action |
|---|---|
| Pull request opened/updated | `terraform plan` posted as PR comment |
| Merged to `main` | `terraform apply` runs automatically |
