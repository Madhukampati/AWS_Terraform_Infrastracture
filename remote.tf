terraform {
  backend "s3" {
    bucket = "bucket-terraform-iac-ansible"
    key    = "terraform.tfstate"
    region = "ap-south-1"

    #this is for state locking
    use_lockfile = true

  }

}

