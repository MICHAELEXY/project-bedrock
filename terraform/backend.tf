terraform {
  backend "s3" {
    bucket = "project-bedrock-tfstate-alt-soe-025-3679"
    key    = "project-bedrock/terraform.tfstate"
    region = "us-east-1"
  }
}
