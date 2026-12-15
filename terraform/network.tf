# The network: a VPC, a public subnet and private subnets, an Internet Gateway, a NAT Gateway and the route tables.

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "votingapp-vpc"
    student = local.student
  }
}

# Find an available Availability Zone in my AWS region.
# Function creates an array of all the AZs in my region, then filters out the ones that are not available. 
data "aws_availability_zones" "available" {
  state = "available"
}

# Create the PUBLIC subnet for the Web server. This will be where I'll put our Web Server and Nat Gateway  
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.main.id                                      #Put the subnet in the main VPC that we just made earlier
  cidr_block              = "10.0.1.0/24"                                        # Assign it this IP range. Will use 1.0 range to signify this subnet              
  availability_zone       = data.aws_availability_zones.available.names[0]       #Use the first AZ from the list found earlier
  map_public_ip_on_launch = true                                                 #Automatically apply it at launch. Remember comptuers need hand holding every step of the way. 

  tags = {
    Name = "votingapp-public-subnet"
    student = local.student    #give it my tag so that verify-teardown.sh can find it later
  }
}

##Having a public subnet doesn't mean it's public! Why would you possibly think that? We need to connect that subnet to an internet gateway so it can talk to the outside world!

# Making the Internet Gateway: connects our VPC to the internet.
resource "aws_internet_gateway" "igw_main" {   # dashes give us syntax errors! Very bad and annoying syntax errors! USE UNDERSCORE FOR TERRAFORM NAMES!
  vpc_id = aws_vpc.main.id      # add internet gateway ti the main VPC

  tags = {
    Name = "votingapp-igw"
    student = local.student
  }
}


# Making and Defining the route table for the public subnet.
resource "aws_route_table" "rt_public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_main.id
  }

  tags = {
    Name = "votingapp-public-rt"
    student = local.student
  }
}

#But like before MAKING IT is not enough, we gotta actually attach it!
# assigning the public rt to the public subnet.
resource "aws_route_table_association" "public_subnet" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.rt_public.id
}



# Private subnet for the Worker server.
resource "aws_subnet" "private_worker" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "votingapp-private-worker"
    student = local.student
  }
}

# Private subnet for the Data server.
resource "aws_subnet" "private_data" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.3.0/24"
  availability_zone       = data.aws_availability_zones.available.names[2]
  map_public_ip_on_launch = false

  tags = {
    Name = "votingapp-private-data"
    student = local.student
  }
}

# Okay now we need a NAT Gateway so that our private subnets can talk to the outside world without being exposed to them. Just like my introverted little brother (whom I love very much)

# We need to create an Elastic IP for it first.
resource "aws_eip" "eip_nat" {
  domain = "vpc"

  tags = {
    Name = "votingapp-nat-eip"
    student = local.student
  }
}

# Now let's make the Nat Gateway
resource "aws_nat_gateway" "ngw_main" {
  allocation_id = aws_eip.eip_nat.id            # This assigns the Elastic IP we just made to the NAT Gateway. This is how it will talk to the outside world.
  subnet_id     = aws_subnet.public_subnet.id   # Put it in the public subnet so it can talk to the outside world. It will then relay that to the private subnets.

  tags = {
    Name = "votingapp-nat"                
    student = local.student
  }

  depends_on = [aws_internet_gateway.igw_main]   # Tell Terraform to make sure the Internet Gateway is made first, before creating the NAT Gateway. 
   #Otherwise it will fail because the NAT Gateway needs to talk to the Internet Gateway to work.
}

# Now we need a private route table for the private subnets. This will tell them to use the NAT Gateway to talk to the outside world.

# Create the private route table and its default route.
resource "aws_route_table" "rt_private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"     # Blocks all IPv4 traffic. AKA anything outside of this VPN
    nat_gateway_id = aws_nat_gateway.ngw_main.id
  }

  tags = {
    Name    = "votingapp-private-rt"
    student = local.student
  }
}

# Now like last time we need to connect the private route table to the subnets.

# Connect Worker to Private Route Table
resource "aws_route_table_association" "private_worker" {
  subnet_id      = aws_subnet.private_worker.id
  route_table_id = aws_route_table.rt_private.id
}

# Connect Data to Private Route Table
resource "aws_route_table_association" "private_data" {
  subnet_id      = aws_subnet.private_data.id
  route_table_id = aws_route_table.rt_private.id
}


