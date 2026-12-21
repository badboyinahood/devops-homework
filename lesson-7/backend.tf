terraform {
  backend "s3" {
    bucket         = "badboyinahood-lesson-7-tfstate-eu-north-1"
    key            = "lesson-7/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "terraform-locks-lesson-7"
    encrypt        = true
  }
}
