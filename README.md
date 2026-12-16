## Employee Management API — Automated CI/CD & AWS Infrastructure Pipeline

A practical DevOps project that automates testing, security scanning, containerization, and AWS infrastructure provisioning for a Python/Flask API using GitHub Actions, Docker, Trivy, and Terraform.

### Problem & Solution

• Challenge Before Automation	Implemented Solution	Practical Impact
Manual deployment and server setup take too much time and often lead to human errors (missing dependencies, configuration drift).

• Automated the entire lifecycle via GitHub Actions from unit tests to live EC2 deployment.	Reduced deployment time from ~20–25 minutes manually to under 4 minutes automatically.

• Risk of deploying untested code or container images with security vulnerabilities.
Added automated Pytest unit tests and Aqua Trivy vulnerability scanning before pushing to Docker Hub.	100% of builds are scanned; images with CRITICAL vulnerabilities are automatically blocked.

• Storing Terraform state locally risks losing track of cloud resources or causing team conflicts.
Configured an Amazon S3 remote backend to store terraform.tfstate securely and centrally.	Reliable infrastructure tracking and full teardown (terraform destroy) in ~90 seconds.


### System Architecture & CI/CD Flow


![Alt text](/docs/Untitled Diagram.drawio.png)

Pipeline Stages:

1. Test (pytest): Runs unit tests automatically on every push or pull_request targeting main.
3. Build, Scan & Push (Docker + Trivy): Builds a version-tagged Docker image (v<run_number>), scans it for CRITICAL vulnerabilities, and pushes it to Docker Hub (on main push only).
4. Provision & Deploy (Terraform + AWS): Connects to the S3 remote backend, provisions the Security Group and EC2 instances in eu-north-1, bootstraps Docker to run the app, and prints the live Public IPs in the GitHub Actions Summary.
5. Manual Teardown (workflow_dispatch): A gated manual workflow requiring a destroy confirmation input to cleanly delete all AWS resources and avoid idle cloud costs.


 ### Tools & Cloud Stack

• Cloud: AWS (EC2, VPC, Security Groups, S3, IAM)
• Infrastructure as Code (IaC): Terraform (with S3 Remote Backend)
• CI/CD: GitHub Actions (Automated Pipeline + Manual Destroy Workflow)
• Containers & Security: Docker, Docker Hub, Aqua Trivy
• Application & Testing: Python 3.11, Flask, Pytest

### Project Structure
![Alt text](./docs/diagram.svg)


1. Create the S3 Bucket for Terraform State

Create an S3 bucket in eu-north-1 before running the pipeline:

```bash
aws s3api create-bucket \
  --bucket <your-unique-s3-bucket-name> \
  --region eu-north-1 \
  --create-bucket-configuration LocationConstraint=eu-north-1
```


2. Configure GitHub Variables & Secrets

Go to Settings → Secrets and variables → Actions in your repository:
• Variables:
	• DOCKER_USERNAME — Your Docker Hub username
	• AWS_REGION — Target AWS region (e.g., eu-north-1)
	
• Secrets:
	• DOCKER_PASSWORD — Your Docker Hub Personal Access Token (Read & Write)
	• AWS_ACCESS_KEY_ID — IAM user access key
	• AWS_SECRET_ACCESS_KEY — IAM user secret key
	

3. Deploy 

• Deploy: Push code to main and open Actions → Summary to get the live EC2 Public IP URLs.
• Destroy: Go to Actions → Destroy AWS Infrastructure → Run workflow, type destroy, and run.
