terraform {
    required_providers {
    aws = {
        source  = "hashicorp/aws"
        version = ">= 6.59, < 7.0"
    }
    }
}



provider "aws" {
    region = "eu-north-1"
}