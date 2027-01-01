terraform {
  backend "s3" {
    bucket       = "app-server-to-store-terraform-state" 
    key          = "eks/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
  }
}
