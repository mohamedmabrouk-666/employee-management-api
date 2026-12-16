terraform {
  backend "s3" {
    bucket       = "app-server-to-store-terraform-states" 
    key          = "employee-management-api/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
