# DONE FOR YOU: the region. verify-teardown.sh reads it from here, so set it only here.
# Add your own variables below (for example, the address that may SSH in).
variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "my_ip_cidr" {
  description = "My public IPv4 address allowed to SSH into the Web server"
  type        = string
}

# Set in terminal with export TF_VAR_my_ip_cidr="$(curl -s https://checkip.amazonaws.com)/32" It will already include the /32 suffix.

