terraform {
  backend "s3" {
    bucket       = "app-server-to-store-terraform-states" 
    key          = "eks/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
  }
}
