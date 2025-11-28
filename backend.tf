terraform {
  backend "s3" {
    bucket         = "noor-terraformstate-uswest2"
    key            = "project6/terraform.tfstate"
    region         = "us-west-2"
    
    encrypt        = true
    
  }
}