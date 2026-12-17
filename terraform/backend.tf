
terraform {
  backend "s3" {   #the backend "s3" tells terraform to use this bucket for state storage. Glad there's already a function for that.
    bucket       = "votingapp-tfstate-amilius-686699774218"
    key          = "votingapp/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
