terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  access_key = "test"
  secret_key = "test"
  region     = "us-east-1"

  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true

  endpoints {
    s3         = "http://localhost:4566"
    ec2        = "http://localhost:4566"
    rds        = "http://localhost:4566"
    iam        = "http://localhost:4566"
    elbv2      = "http://localhost:4566"
    cloudfront = "http://localhost:4566"
  }
}