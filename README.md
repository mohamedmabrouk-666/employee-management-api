Employee Management API — Automated CI/CD & AWS Infrastructure Pipeline

A practical DevOps project that automates testing, security scanning, containerization, and AWS infrastructure provisioning for a Python/Flask API using GitHub Actions, Docker, Trivy, and Terraform.

📌 Problem & Solution


Challenge Before Automation	Implemented Solution	Practical Impact
Manual server setup and deployment take too long and are prone to human error.
	Automated the full workflow using GitHub Actions from testing to EC2 deployment.	Cut deployment time from ~25 minutes manually to under 4 minutes automatically.
Risk of deploying broken code or vulnerable container images.
	Added automated Pytest unit tests and Trivy image scanning before pushing to Docker Hub.	100% of builds are scanned; images with CRITICAL vulnerabilities are automatically blocked.
Local Terraform state files can get lost or cause conflicts across environments.
	Configured an Amazon S3 remote backend to store terraform.tfstate centrally.	Reliable state tracking and clean infrastructure teardown (Destroy) in ~90 seconds.


🏗️ Architecture Diagram


How the Pipeline Works:

1. Test (pytest): Runs unit tests automatically on every push or pull_request to main.
2. Build, Scan & Push (Docker + Trivy): Builds a version-tagged Docker image (v<run_number>), scans it for CRITICAL vulnerabilities, and pushes it to Docker Hub (on main push only).
3. Provision & Deploy (Terraform + AWS): Connects to the S3 remote backend, creates the Security Group and EC2 instances in eu-north-1, starts the Docker container, and prints the live Public IPs in the GitHub Actions Summary.
4. Clean Teardown (workflow_dispatch): A separate manual workflow protected by a destroy confirmation input to safely remove all AWS resources when not in use.

🛠️ Tech Stack

• Cloud Provider: AWS (EC2, VPC, Security Groups, S3, IAM)
• Infrastructure as Code: Terraform
• CI/CD: GitHub Actions
• Containers & Security: Docker, Docker Hub, Aqua Trivy
• Application & Testing: Python 3.11, Flask, Pytest

📂 Project Structure

Show Code
Download diagram SVG

⚙️ Setup & Usage


1. Create the S3 Bucket for Terraform State

Create an S3 bucket in eu-north-1 before running the pipeline:
bash
aws s3api create-bucket \
  --bucket <your-unique-s3-bucket-name> \
  --region eu-north-1 \
  --create-bucket-configuration LocationConstraint=eu-north-1
Use code with caution.

2. Configure GitHub Variables & Secrets

Go to Settings → Secrets and variables → Actions in your repository:
• Variables:
	• DOCKER_USERNAME — Your Docker Hub username
• Secrets:
	• DOCKER_PASSWORD — Your Docker Hub Personal Access Token
	• AWS_ACCESS_KEY_ID — IAM user access key
	• AWS_SECRET_ACCESS_KEY — IAM user secret key
	• AWS_REGION — Target AWS region (e.g., eu-north-1)

3. Deploy & Destroy

• Deploy: Push code to main and check the Actions → Summary tab for the live EC2 Public IP URLs.
• Destroy: Go to Actions → Destroy AWS Infrastructure → Run workflow, type destroy, and run.
