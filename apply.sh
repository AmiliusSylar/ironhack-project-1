#!/usr/bin/env bash

# Stop the script if a command fails.
set -euo pipefail

# Move to the project root, wherever this script is run from.
cd "$(dirname "$0")"

# Get the current public IPv4 address.
MY_IP=$(curl -fsS https://checkip.amazonaws.com)

# Add /32 to allow SSH access from this single IP address.
export TF_VAR_my_ip_cidr="${MY_IP}/32"

# Move into the Terraform folder.
cd terraform

# Create or update the AWS infrastructure.
terraform apply
