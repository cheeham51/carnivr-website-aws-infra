terraform {
  backend "s3" {
    key    = "infra/terraform.tfstate"
    region = "ap-southeast-2"
    # bucket is injected at init time:
    #   terraform init -backend-config="bucket=YOUR_STATE_BUCKET"
    # In CI this is passed via the TF_STATE_BUCKET GitHub Actions variable.
  }
}
