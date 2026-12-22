terraform {
  backend "s3" {
    bucket         = "badboyinahood-lesson-8-9-tfstate-eu-north-1"
    key            = "lesson-8-9/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "terraform-locks-lesson-8-9"
    encrypt        = true
  }
}
