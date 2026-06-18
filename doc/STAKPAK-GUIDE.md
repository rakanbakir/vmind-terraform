# Stakpak Usage Guide

## Overview
Stakpak is a terminal-based DevOps agent that helps with cloud infrastructure, CI/CD, automation, monitoring, and system reliability. It runs as an AI assistant in your terminal, capable of executing commands, analyzing code, and managing infrastructure autonomously.

## Installation
```bash
# Download and install
curl -sSL https://stakpak.dev/install.sh | sh

# Verify installation
stakpak --version
```

## Authentication
```bash
# Login with API key
stakpak auth login --api-key YOUR_API_KEY

# Or use Anthropic provider directly
stakpak auth login --provider anthropic --api-key YOUR_ANTHROPIC_KEY
```

## Basic Usage
Stakpak operates through natural language commands. Just describe what you want to do:

```
"Deploy this app to Kubernetes"
"Check the health of my services"
"Analyze this Terraform code for security issues"
"Set up monitoring for my infrastructure"
```

## Core Capabilities

### Infrastructure as Code
- **Terraform**: Validate, plan, apply, and analyze Terraform configurations
- **Kubernetes**: Deploy manifests, check cluster health, troubleshoot pods
- **Cloud Providers**: AWS, GCP, Azure resource management
- **Docker**: Build, push, and run containers

### CI/CD Pipelines
- **GitHub Actions**: Create and debug workflows
- **Jenkins**: Configure jobs and pipelines
- **ArgoCD**: Set up GitOps deployments

### Monitoring & Observability
- **Prometheus**: Configure metrics collection
- **Grafana**: Create dashboards
- **ELK Stack**: Set up log aggregation
- **AlertManager**: Configure alerting rules

### Security & Compliance
- **SAST Scanning**: Code security analysis
- **Secret Detection**: Find exposed credentials
- **Compliance Checks**: CIS benchmarks, best practices

## Tool Ecosystem

### File Operations
- **View files**: Read local/remote files, search with grep/glob
- **Edit files**: String replacement, create new files
- **Remote access**: SSH to servers for file operations

### Command Execution
- **Local commands**: Run shell commands on your machine
- **Remote commands**: Execute commands on remote servers via SSH
- **Background tasks**: Run long-running commands asynchronously

### Cloud APIs
- **AWS CLI**: EC2, S3, RDS, Lambda operations
- **GCP**: Compute Engine, Cloud Storage, BigQuery
- **Azure**: VMs, AKS, storage accounts

### Development Tools
- **Git**: Repository management, commits, branches
- **Docker**: Container operations
- **Kubernetes**: kubectl operations, Helm charts

## Autopilot Mode
Stakpak can run 24/7 for autonomous operations:

### Setup
```bash
# Start autopilot service
stakpak up --non-interactive

# Check status
stakpak autopilot status
```

### Scheduled Tasks
```bash
# Add a daily health check
stakpak autopilot schedule add health-check \
  --cron '0 9 * * *' \
  --check ./health-script.sh \
  --trigger-on failure \
  --prompt 'Health check failed - investigate and fix'

# List schedules
stakpak autopilot schedule list
```

### Notification Channels
```bash
# Slack notifications
stakpak autopilot channel add slack \
  --bot-token xoxb-YOUR-BOT-TOKEN \
  --app-token xapp-YOUR-APP-TOKEN

# Telegram
stakpak autopilot channel add telegram \
  --token YOUR_TELEGRAM_BOT_TOKEN
```

## Knowledge Store
Stakpak maintains a persistent knowledge base:

```bash
# View stored knowledge
stakpak ak tree

# Read a document
stakpak ak cat path/to/doc.md

# Store new knowledge
echo "My findings..." | stakpak ak write my-findings.md
```

## Task Management
Use the task board for complex multi-step work:

```bash
# Create a task board
stakpak board create board "My Project"

# Add tasks
stakpak board create card <board-id> "Deploy app" \
  --description "Deploy the web app to production"

# Track progress
stakpak board update card <card-id> --status in-progress --assign-to-me
```

## Best Practices

### Security First
- Never expose secrets in commands or files
- Use secure credential storage (Vault, AWS SSM)
- Validate all changes before applying

### Infrastructure as Code
- Always use IaC for infrastructure changes
- Test changes in development first
- Keep infrastructure and application code separate

### Monitoring
- Set up comprehensive monitoring from day one
- Use structured logging (JSON format)
- Configure alerts for critical metrics

### Automation
- Automate repetitive tasks with scripts
- Use GitOps for application deployments
- Implement CI/CD pipelines for code changes

## Common Workflows

### Application Deployment
1. Analyze application code and dependencies
2. Create Dockerfile and Kubernetes manifests
3. Set up CI/CD pipeline
4. Deploy to staging, test, then production
5. Configure monitoring and alerts

### Infrastructure Setup
1. Design architecture with IaC (Terraform)
2. Provision cloud resources
3. Configure networking and security
4. Deploy Kubernetes cluster
5. Set up monitoring and logging

### Troubleshooting
1. Gather system information (logs, metrics, configs)
2. Identify root cause through analysis
3. Implement fix with rollback plan
4. Test fix and monitor for recurrence
5. Document incident and resolution

## Getting Help
- **Documentation**: https://stakpak.gitbook.io/docs
- **Community**: Join the Stakpak Discord/Slack
- **Support**: Contact support@stakpak.dev

## Example Commands

```bash
# Analyze a Terraform file
"Review this main.tf for best practices"

# Deploy to Kubernetes
"Deploy this app using the provided manifests"

# Set up monitoring
"Configure Prometheus and Grafana for this cluster"

# Security scan
"Scan this codebase for security vulnerabilities"

# Infrastructure audit
"Check this AWS account for unused resources"
```

Stakpak is designed to be your DevOps partner - describe your goals in plain English, and it will handle the technical details.