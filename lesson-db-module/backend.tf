terraform {
  backend "s3" {
    bucket         = "badboyinahood-lesson-db-module-tfstate-eu-north-1"
    key            = "lesson-db-module/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "terraform-locks-lesson-db-module"
    encrypt        = true
  }
}
