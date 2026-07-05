# B9IS121 AWS Container Deployment

## Project Title

**Automated Container Deployment and Administration in the Cloud**

This repository contains the technical artefacts for the B9IS121 Network Systems and Administration assessment. The project demonstrates an automated deployment workflow where Terraform provisions AWS cloud infrastructure, Ansible configures the EC2 server, Docker runs a containerised web application, and GitHub Actions provides CI/CD automation.

---

## Project Overview

The objective of this project is to automate the deployment of a cloud-based server running a Docker container. The implementation uses AWS as the cloud platform and integrates multiple automation tools to reduce manual configuration and improve repeatability.

The final deployed application is a simple Nginx-based web page running inside a Docker container on an AWS EC2 instance.

**Live application URL:**

```text
http://108.130.79.62
```

> Note: The public IP address may change if the EC2 instance is destroyed and recreated using Terraform.

---

## Tools and Technologies Used

| Tool / Service | Purpose |
|---|---|
| AWS EC2 | Cloud server used to host the Docker container |
| AWS Security Group | Controls inbound and outbound network traffic |
| Terraform | Provisions AWS infrastructure as code |
| Ansible | Configures the EC2 instance and automates Docker/app deployment |
| Docker | Containerises and runs the sample web application |
| Nginx | Lightweight web server used inside the Docker container |
| GitHub | Version control repository for all project artefacts |
| GitHub Actions | CI/CD pipeline for automated deployment |
| WSL Ubuntu | Local control environment used to run Terraform and Ansible |

---

## Architecture Overview

The deployment follows this workflow:

```text
Developer
   |
   | git push
   v
GitHub Repository
   |
   | triggers CI/CD workflow
   v
GitHub Actions
   |
   | runs Ansible over SSH
   v
AWS EC2 Instance
   |
   | Docker installed and configured
   v
Docker Container
   |
   | port 80
   v
Web Application in Browser
```

Terraform is responsible for creating the AWS EC2 infrastructure. Ansible then connects to the Terraform-created EC2 instance through SSH, installs Docker, copies the web application files, builds the Docker image and runs the container. GitHub Actions automates the Ansible deployment when code is pushed to the repository.

---

## Repository Structure

```text
b9is121-aws-container-deployment/
│
├── .github/
│   └── workflows/
│       └── deploy.yml
│
├── ansible/
│   ├── install_docker.yml
│   └── deploy_app.yml
│
├── app/
│   ├── Dockerfile
│   └── index.html
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
│
├── .gitignore
└── README.md
```

---

## Infrastructure Provisioning with Terraform

Terraform is used to automate the creation of AWS infrastructure. The Terraform configuration creates:

- One AWS EC2 instance
- One AWS security group
- SSH inbound rule on port 22
- HTTP inbound rule on port 80
- Output values for public IP, public DNS and security group ID

### Terraform Files

| File | Purpose |
|---|---|
| `main.tf` | Defines AWS provider, Ubuntu AMI, EC2 instance and security group |
| `variables.tf` | Stores configurable values such as AWS region, key pair name and SSH CIDR |
| `outputs.tf` | Displays EC2 public IP, public DNS and security group ID after deployment |

### Terraform Commands

Navigate to the Terraform folder:

```bash
cd terraform
```

Initialise Terraform:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Check the execution plan:

```bash
terraform plan -var="ssh_cidr=YOUR_PUBLIC_IP/32"
```

Apply the infrastructure:

```bash
terraform apply -var="ssh_cidr=YOUR_PUBLIC_IP/32"
```

Example:

```bash
terraform apply -var="ssh_cidr=27.58.69.26/32"
```

After successful execution, Terraform outputs the EC2 public IP address:

```text
instance_public_ip = "108.130.79.62"
```

This IP address is then used in the Ansible inventory and for browser testing.

---

## Server Configuration with Ansible

Ansible is used for configuration management. It connects to the EC2 instance through SSH using the AWS key pair and automates server setup.

### Ansible Inventory

The inventory file is created locally as:

```text
ansible/inventory.ini
```

Example:

```ini
[webserver]
108.130.79.62 ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/b9is121-key.pem ansible_python_interpreter=/usr/bin/python3
```

> The inventory file is ignored by Git because it contains environment-specific values.

### Test Ansible Connection

```bash
cd ansible
ansible -i inventory.ini webserver -m ping
```

Expected result:

```text
"ping": "pong"
```

This confirms that Ansible can connect to the AWS EC2 instance.

---

## Docker Installation Playbook

The file `ansible/install_docker.yml` automates Docker installation and service configuration.

It performs the following tasks:

1. Updates the package index
2. Installs Docker
3. Starts the Docker service
4. Enables Docker to start automatically on boot
5. Adds the Ubuntu user to the Docker group

Run the playbook:

```bash
ansible-playbook -i inventory.ini install_docker.yml
```

A successful run should show:

```text
failed=0
```

---

## Docker Application Deployment

The file `ansible/deploy_app.yml` automates deployment of the containerised web application.

It performs the following tasks:

1. Creates an application directory on EC2
2. Copies application files to the server
3. Builds a Docker image
4. Removes any existing container with the same name
5. Runs the Docker container on port 80

Run the playbook:

```bash
ansible-playbook -i inventory.ini deploy_app.yml
```

A successful run should show:

```text
failed=0
```

---

## Sample Web Application

The sample web application is stored in the `app` folder.

### `index.html`

This file contains the basic webpage displayed in the browser.

### `Dockerfile`

The Dockerfile uses the Nginx Alpine image:

```dockerfile
FROM nginx:alpine
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 80
```

The container exposes port 80 so that the web application can be accessed using the EC2 public IP address.

---

## CI/CD Pipeline with GitHub Actions

GitHub Actions is used to automate deployment whenever code is pushed to the `main` branch.

The workflow file is located at:

```text
.github/workflows/deploy.yml
```

The CI/CD pipeline performs the following steps:

1. Checks out the repository
2. Installs Ansible on the GitHub runner
3. Configures the SSH private key from GitHub Secrets
4. Creates the Ansible inventory dynamically
5. Runs the Docker installation playbook
6. Runs the Docker deployment playbook

### Required GitHub Secrets

The following secrets must be added in GitHub:

```text
Repository → Settings → Secrets and variables → Actions
```

| Secret Name | Value |
|---|---|
| `EC2_HOST` | EC2 public IP address, for example `108.130.79.62` |
| `EC2_SSH_KEY` | Full private key content from `b9is121-key.pem` |

The private key must never be committed to GitHub.

---

## Testing and Verification

### Check Docker Container on EC2

SSH into the EC2 instance:

```bash
ssh -i ~/.ssh/b9is121-key.pem ubuntu@108.130.79.62
```

Check running containers:

```bash
docker ps
```

Expected result:

```text
b9is121-container
0.0.0.0:80->80/tcp
```

Test from inside the EC2 server:

```bash
curl http://localhost
```

Open the web application in a browser:

```text
http://108.130.79.62
```

Expected output:

```text
B9IS121 Network Systems and Administration
Automated Container Deployment on AWS
This application is running inside a Docker container on an AWS EC2 instance.
```

---

## Security Configuration

The AWS security group allows:

| Type | Port | Source | Purpose |
|---|---:|---|---|
| SSH | 22 | Administrator IP or temporary CI/CD access | Ansible and SSH access |
| HTTP | 80 | 0.0.0.0/0 | Public access to the web application |

For local-only deployment, SSH should be restricted to the administrator's public IP. For GitHub Actions deployment, wider SSH access may be temporarily required because GitHub-hosted runners use dynamic public IP addresses. After the CI/CD demonstration, SSH access should be restricted again where possible.

Sensitive files and credentials are excluded using `.gitignore`.

---

## `.gitignore` Configuration

The repository excludes sensitive and environment-specific files:

```text
*.pem
*.zip
.terraform/
terraform.tfstate
terraform.tfstate.backup
ansible/inventory.ini
aws/
```

These files should not be uploaded because they may contain private credentials, local state or machine-specific configuration.

---

## Cleanup

To avoid unnecessary AWS usage or charges, destroy the Terraform-created infrastructure after the assessment/demo if it is no longer needed.

Run:

```bash
cd terraform
terraform destroy -var="ssh_cidr=YOUR_PUBLIC_IP/32"
```

Example:

```bash
terraform destroy -var="ssh_cidr=27.58.69.26/32"
```

Type:

```text
yes
```

This removes the EC2 instance and security group created by Terraform.

---

## Final Deployment Summary

This project successfully demonstrates automated container deployment and administration in the cloud. Terraform provisions the AWS infrastructure, Ansible configures the EC2 server and installs Docker, Docker runs the Nginx-based web application, and GitHub Actions provides automated CI/CD deployment from the GitHub repository.
