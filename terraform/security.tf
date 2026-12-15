
# The firewall: one security group per machine (web-server, worker-server, data-server).

#Security group for the Web Server
# Web server needs 3 types of incoming connections. 
# 22 - from my public Ip for SSH admin
# 80 - for anyone to access the voiting app
# 8080 - for anyone who wants to access the results app

resource "aws_security_group" "web_sg" {
  name        = "votingapp-web-sg"
  description = "Allow SSH and HTTP inbound traffic to the Web Server"
  vpc_id      = aws_vpc.main.id

  # Allow SSH from my own puublic IPaddress (set in Variables.tf) 
  ingress {
    description = "SSH from my public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr] # uses the variable we set up in Variables.tf 
  }

  # Allow visitors to access the whole vote application. This is the only port that should be open to the world.
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow the visitors to access the results. 
  ingress {
    description = "Access the Results"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow the web server to make outbound connections
  egress {
    description = "Allow outbound connections from the web server"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "votingapp-web-sg"
    student = local.student
  }
}

# Security Group for Worker Server
resource "aws_security_group" "worker_sg" {
  name        = "votingapp-worker-sg"
  description = "Controls the traffic to the Worker server"
  vpc_id      = aws_vpc.main.id

  # Allow SSH from the web server only (the jump host)
  ingress {
    description     = "SSH from Web Server"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id] # Allows a connection from a machine that has the Web security group attached. Because the Web Server is the JUMP HOST. 
  }

  # Outbound connection to other services
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "votingapp-worker-sg"
    student = local.student
  }
}

# Data Security Group
# 22 SSH from web security sg's
# 6379 Redis from web and worker sg's
# 5432 PostgreSQL from web and worker sg's   
# Five incoming rules, 1 rule to say all traffic can be outbound

# Set up group
resource "aws_security_group" "data_sg" {
  name        = "votingapp-data-sg"
  description = "controls inbound traffic to the Data server"
  vpc_id      = aws_vpc.main.id

  # Allow SSH from the web server only! (jump host) 
  ingress {
    description     = "SSH from web server"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  # Allow Redis connections from Work Server

  ingress {
    description     = "Redis from Web server"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  # Allow Redis connections from the Worker server.
  ingress {
    description     = "Redis from Worker server"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.worker_sg.id]
  }

  # Allow PostgreSQL connections from the Web server.
  ingress {
    description     = "PostgreSQL from Web server"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  # Allow PostgreSQL connections from the Worker server.
  ingress {
    description     = "PostgreSQL from Worker server"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.worker_sg.id]
  }

  # Allow outbound connections.
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "votingapp-data-sg"
    student = local.student
  }
}
