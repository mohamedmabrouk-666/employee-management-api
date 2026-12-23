terraform {
  backend "s3" {
    bucket       = "app-server-to-store-terraform-states" 
    key          = "employee-management-api/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
  }
}
