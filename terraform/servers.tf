# The three servers. Tag Name them web-server, worker-server and data-server so the whole class talks about the same machines.

# From the Lab Instructions: All three need IMDSv2 as well!!! t3 family is good enough. They are not all the same size

# Worker should have t3micro because it basically runs a couple of lines of code. 
# Web should have t3.small because it showcases the UI, takes the imput, sends it out, handles the HTTP, etc. 
# t3Medium for dataserver because it stores everythings

# Web server for the Vote+Results Apps in a Public Subnet
# Worker for processing the votes in a private subnet
# Data for the Redis and PostgreSQL in the private subnet

# Look up the latest stable Ubuntu 24.04 LTS AMI.
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}


# Set up the Web Server, put it in the public subnet with the web security group
resource "aws_instance" "web" {
  ami           = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = "t3.small"

  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id] # Applying the web security group/settings preset we configured earlier here

  associate_public_ip_address = true

  key_name = aws_key_pair.votingapp.key_name

  metadata_options {
    http_tokens = "required" #IMDSv2 requirement
  }

  tags = {
    Name    = "web-server"
    student = local.student
  }
}


# Set up the Worker Server, place it in the first private subnet and apply the worker security group/settings

resource "aws_instance" "worker" {
  ami           = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.private_worker.id
  vpc_security_group_ids = [aws_security_group.worker_sg.id]

  associate_public_ip_address = false # not exposed to the outside world

  key_name = aws_key_pair.votingapp.key_name

  metadata_options {
    http_tokens = "required" #IMDSv2 requirement
  }

  tags = {
    Name    = "worker-server"
    student = local.student
  }
}


# Data server: hosts Redis and PostgreSQL.
resource "aws_instance" "data" {
  ami           = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = "t3.medium"

  subnet_id              = aws_subnet.private_data.id
  vpc_security_group_ids = [aws_security_group.data_sg.id] #assign it our data security groups

  associate_public_ip_address = false # not exposed to the public

  key_name = aws_key_pair.votingapp.key_name

  metadata_options {
    http_tokens = "required" #IMDSv2 requirement
  }

  tags = {
    Name    = "data-server"
    student = local.student
  }
}



