# The SSH key pair for the three servers, created by Terraform. deploy.sh and the checker expect:
#   - the key pair is named votingapp-<your handle> (the whole class shares one AWS account)
#   - the private key is written to votingapp.pem in the root of the repository (never commit it)
#   - all three servers use this one key pair

resource "tls_private_key" "votingapp_pvtkey" { # create the privatekey and give it the terrafirm Reference "votingapp_pvtkey"
  algorithm = "RSA"
}

resource "aws_key_pair" "votingapp" {                              # Make a keypair
  key_name   = "votingapp-${local.student}"                        # Name it  (with our student handle)
  public_key = tls_private_key.votingapp_pvtkey.public_key_openssh # It can be opened with the privtekey we made earlier
}

resource "local_file" "private_key" {                                # Make a local file called "prvate key"
  content         = tls_private_key.votingapp_pvtkey.private_key_pem # set the contnet to the private key resoruce we made earlier
  filename        = "${path.module}/../votingapp.pem"                # where we save the file
  file_permission = "0600"                                           # set the permissions for it. Owner R+W, everthing else none
}

