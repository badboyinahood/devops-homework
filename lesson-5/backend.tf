terraform {
  backend "s3" {
    bucket         = "badboyinahood-lesson-5-tfstate-eu-north-1"
    key            = "lesson-5/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
