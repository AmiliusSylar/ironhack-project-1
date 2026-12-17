This project deploys a voting application across three AWS EC2 instances iusing terraform and configures them using a ./deploy.sh automation script.

The whole thing is hosgted in AWS using a custom VPC with one public subnet hosting the "Web"server, and two private subnets hosting "Worker"and "Data" individually.

# Important Specs/Information
+------------------------+----------------------------------+
| AWS INFRASTRUCTURE     | CONFIGURATION                     |
+------------------------+----------------------------------+
| AWS Region             | us-east-1                        |
| VPC                    | 10.0.0.0/16                      |
| Public Subnet          | 10.0.1.0/24                      |
| Worker Private Subnet  | 10.0.2.0/24                      |
| Data Private Subnet    | 10.0.3.0/24                      |
+------------------------+----------------------------------+
| COMPUTE RESOURCES      |                                  |
+------------------------+----------------------------------+
| Web Server             | t3.small                         |
| Worker Server          | t3.micro                         |
| Data Server            | t3.medium                        |
| Operating System       | Ubuntu Server 24.04 LTS          |
+------------------------+----------------------------------+
| MANAGEMENT             |                                  |
+------------------------+----------------------------------+
| Infrastructure as Code | Terraform                        |
| Remote State           | Amazon S3                        |
| State Locking          | S3 Native Lockfile               |
| Deployment             | Bash + SSH                       |
| Service Management     | systemd                          |
+------------------------+----------------------------------+

# Security Groups and Network Access Information:
+----------+----------------------+-------------------------------+
| SERVER   | PORT                 | ACCESS                        |
+----------+----------------------+-------------------------------+
| WEB      | 22 (SSH)             | Deploying user's IP only      |
|          | 80 (HTTP)            | Public                        |
|          | 8080 (Result)        | Public                        |
+----------+----------------------+-------------------------------+
| WORKER   | 22 (SSH)             | Web Security Group only       |
+----------+----------------------+-------------------------------+
| DATA     | 22 (SSH)             | Web Security Group only       |
|          | 6379 (Redis)         | Web + Worker Security Groups  |
|          | 5432 (PostgreSQL)    | Web + Worker Security Groups  |
+----------+----------------------+-------------------------------+

# Application Architecture and Services:
+----------+----------------------+-------------------------------+
| SERVER   | APPLICATION / SERVICE| TECHNOLOGY                    |
+----------+----------------------+-------------------------------+
| WEB      | Vote                 | Python / Flask / Gunicorn    |
|          | Result               | Node.js / Express             |
+----------+----------------------+-------------------------------+
| WORKER   | Vote Worker          | .NET 10                      |
+----------+----------------------+-------------------------------+
| DATA     | Redis                | Redis                        |
|          | Database             | PostgreSQL 16                 |
+----------+----------------------+-------------------------------+

# Intended Service Map:
       USER
        |
        | HTTP :80
        v
   +----------+
   |   VOTE   |
   |  Flask   |
   +----------+
        |
        | Stores incoming votes
        v
   +----------+
   |  REDIS   |
   +----------+
        |
        | Worker processes votes
        v
   +----------+
   |  WORKER  |
   |  .NET 10 |
   +----------+
        |
        | Stores processed votes
        v
   +-------------+
   | POSTGRESQL  |
   +-------------+
        ^
        | Reads results
        |
   +----------+
   |  RESULT  |
   | Node.js  |
   +----------+
        ^
        |
     USER
   HTTP :8080


# Prerequisites
-------------
Before deploying the project, make sure the following tools and access are available.
+----------------+--------------------------------------------------+
| TOOL           | PURPOSE                                          |
+----------------+--------------------------------------------------+
| AWS CLI        | Communicate with AWS and verify infrastructure   |
| Terraform      | Provision AWS infrastructure (v1.10 or newer)   |
| OpenSSH        | Connect to EC2 instances                         |
| Bash           | Run the automation scripts                     |
| curl           | Retrieve public IP and test application endpoints|
+----------------+--------------------------------------------------+

# AWS Access
----------
- An AWS account with permissions to create and manage the required AWS resources.
- AWS CLI configured with valid credentials.
- Access to the existing Terraform remote-state S3 bucket.

# **Important** Project Files
+----------------------+-----------------------------------------------+
| FILE                 | PURPOSE                                       |
+----------------------+-----------------------------------------------+
| apply.sh             | Retrieves public IP and runs Terraform       |
| deploy.sh            | Deploys and configures the applications       |
| verify-teardown.sh   | Checks whether project infrastructure remains|
| votingapp.pem        | Generated SSH private key for EC2 access     |
+----------------------+-----------------------------------------------+

**Important: The SSH private key and Terraform state contain sensitive information. Never commit them to the Git repository.**

# Provisioning the Infrastructure
-------------------------------
The AWS infrastructure is provisioned using the apply.sh script.

From the project root, run: ./apply.sh

The script performs the following steps:

1. Retrieves your current public IPv4 address using curl.
2. Adds /32 to the address and exports it as TF_VAR_my_ip_cidr, restricting SSH access to your current IP.
3. Moves into the terraform/ directory.
4. Runs terraform apply to create or update the AWS infrastructure.
5. Terraform provisions the VPC, subnets, gateways, route tables, security groups, EC2 instances and SSH configuration.
6. Once Terraform completes successfully, it displays the infrastructure outputs, including:
- Web server public IP address.
- Worker server private IP address.
- Data server private IP address.
- Vote application URL.
- Result application URL.

**Important: Review the Terraform execution plan before approving the changes. Type yes when prompted to apply them.**

Provisioning creates the infrastructure **but does not deploy the voting application**. Application deployment is the step after.


# Deploying the Application
---------------------------

After Terraform has successfully provisioned the infrastructure, deploy the application by running the following command from the project root:

```bash
./deploy.sh
```

The deployment script performs the following steps:

1. Retrieves the public and private IP addresses from Terraform outputs.
2. Connects to all three EC2 instances using the generated SSH configuration.
3. Configures the **Data Server**, installing and setting up Redis and PostgreSQL.
4. Configures the **Worker Server**, installing the .NET 10 SDK, copying the application files and building the Worker application.
5. Configures the **Web Server**, installing and setting up the Vote and Result applications.
6. Creates and configures the required systemd services so the applications can run in the background and restart automatically if they fail.
7. Checks that the services are running and tests both public application endpoints.

The deployment order is:

**Data → Worker → Web**

This order ensures that the databases are configured before the Worker and Web applications attempt to communicate with them.

Once deployment completes successfully, the script prints the application URLs.

**Important:** Run `./deploy.sh` only after `./apply.sh` **has completed successfully.** The deployment script **depends on the Terraform outputs and generated SSH configuration**.

# Accessing the Application
---------------------------

Once deployment has completed successfully, both applications can be accessed through a web browser.

### Public Application URLs
---------------------------

| Application | URL | Description |
|---|---|---|
| Vote | `http://<WEB_PUBLIC_IP>` | Voting interface |
| Result | `http://<WEB_PUBLIC_IP>:8080` | Live voting results |

Replace `<WEB_PUBLIC_IP>` with the public IP address displayed in the Terraform outputs.

### Connecting to the EC2 Instances

SSH configuration is automatically generated by Terraform. It creates three SSH aliases:

- `voting-web`
- `voting-worker`
- `voting-data`

Connect to the Web server directly:

```bash
ssh voting-web
```

The Worker and Data servers do not have public IP addresses. To access them, SSH uses the Web server as a jump host through `ProxyJump`.

```bash
ssh voting-worker
ssh voting-data
```

**Important:** SSH access to the Web server is restricted to the public IP address configured during provisioning. If your public IP changes, run `./apply.sh` again to update the security group rule.

# Verification and Troubleshooting
----------------------------------

If anything is not behaving as expected, I used following commands can be used to investigate the services on each server. **Make sure you are SSH'd into the proper server** (happen to me too many times)

### Check service status

Run these commands from your local machine using the generated SSH aliases.

**Data Server**
```bash
ssh voting-data "sudo systemctl status redis-server postgresql"
```

**Worker Server**
```bash
ssh voting-worker "sudo systemctl status worker"
```

**Web Server**
```bash
ssh voting-web "sudo systemctl status vote result"
```

### Inspect service logs

If a service fails to start or behaves unexpectedly, inspect its systemd logs.

```bash
sudo journalctl -u SERVICE_NAME -n 50 --no-pager
```

Replace `SERVICE_NAME` with the relevant service name (`vote`, `result`, `worker`, `redis-server` or `postgresql`).

### Test application endpoints

The following commands can be used to check whether the public applications respond successfully.

```bash
curl -I http://<WEB_PUBLIC_IP>
curl -I http://<WEB_PUBLIC_IP>:8080
```
A successful HTTP response indicates that the endpoint is reachable. These checks do not, by themselves, verify the entire voting workflow.

# Teardown and Cleanup

When the project is no longer needed, the AWS infrastructure can be destroyed using Terraform.

### 1. Destroy the infrastructure

From the project root, run:

```bash
cd terraform
terraform destroy
```

Terraform displays a destruction plan showing which resources will be removed.

Review the plan and type `yes` when prompted to confirm.

This removes the project infrastructure, including:

- EC2 instances
- VPC and subnets
- Internet Gateway and NAT Gateway
- Elastic IP addresses
- Route tables and security groups
- Generated AWS key pair

### 2. Remove the local SSH private key

After the infrastructure has been destroyed, remove the generated private key from the project directory:

```bash
cd ..
rm -f votingapp.pem
```

The private key is no longer needed once the EC2 instances have been removed.

### 3. Verify the teardown

Run the verification script from the project root:

```bash
./verify-teardown.sh
```

The script checks for remaining project-related AWS resources and verifies that the local SSH private key has been removed.

A successful verification confirms that the resources covered by the script have been cleaned up.

### 4. Terraform remote state

**Important:** The Terraform state bucket is intentionally retained after teardown.

The S3 bucket stores the remote Terraform state and its version history, allowing the project