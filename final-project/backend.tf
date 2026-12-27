terraform {
  backend "s3" {
    bucket         = "badboyinahood-final-project-tfstate-eu-north-1"
    key            = "final-project/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "terraform-locks-final-project"
    encrypt        = true
  }
}
