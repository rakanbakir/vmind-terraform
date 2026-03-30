# Jenkins Jobs Configuration

This directory contains XML configuration files for Jenkins jobs that are automatically created via Terraform.

## Job Templates

### 1. `magic-ai-cicd-job.xml`
**Job Name**: `magic-ai-dev-pipeline`

**Description**: Main CI/CD pipeline for Magic AI application

**Features**:
- Pipeline script from SCM (Bitbucket)
- Environment selection parameter
- Build parameters: SKIP_TESTS, FORCE_DEPLOY
- Automatic triggers: Bitbucket webhook + SCM polling (every 5 minutes)
- Keeps last 30 builds

**Template Variables**:
- `${git_repository_url}` - Git repository URL
- `${git_branch}` - Branch to build
- `${jenkinsfile_path}` - Path to Jenkinsfile in repo
- `${environment}` - Target environment
- `${environment_choices}` - Available environment options

---

### 2. `magic-ai-logs-fetcher-job.xml`
**Job Name**: `magic-ai-logs-fetcher`

**Description**: Fetches logs from Magic AI pods in the test namespace

**Features**:
- Kubernetes pod agent with kubectl
- Runs in `jenkins-agents` namespace
- Uses `jenkins-agent` service account
- Keeps last 20 builds for 7 days
- No automatic triggers (manual execution)

**Pipeline**:
```groovy
- Finds magic-ai-dev pod in test namespace
- Fetches and displays logs
- Fails if pod not found
```

---

### 3. `magic-ai-seeder-job.xml`
**Job Name**: `magic-ai-seeder`

**Description**: Runs Laravel database seeders on Magic AI application

**Features**:
- Kubernetes pod agent with kubectl
- Parameterized build with `SEED_CLASS` input
- Default seeder: `DashboardWidgetSeeder`
- Keeps last 20 builds for 7 days

**Pipeline**:
```groovy
- Finds magic-ai-dev pod in test namespace
- Executes: php artisan db:seed --class=${SEED_CLASS}
- Fails if pod not found
```

---

### 4. `magic-ai-migrations-job.xml`
**Job Name**: `magic-ai-migrations`

**Description**: Runs Laravel database migrations on Magic AI application

**Features**:
- Kubernetes pod agent with kubectl
- Runs in `jenkins-agents` namespace
- Uses `jenkins-agent` service account
- Keeps last 20 builds for 7 days

**Pipeline**:
```groovy
- Finds magic-ai-dev pod in test namespace
- Executes: php artisan migrate
- Fails if pod not found
```

---

### 5. `magic-ai-cache-clear-job.xml`
**Job Name**: `magic-ai-cache-clear`

**Description**: Clears all Laravel caches on Magic AI application

**Features**:
- Kubernetes pod agent with kubectl
- Clears config, cache, view, and route caches
- Keeps last 20 builds for 7 days

**Pipeline**:
```groovy
- Finds magic-ai-dev pod in test namespace
- Executes:
  - php artisan config:clear
  - php artisan cache:clear
  - php artisan view:clear
  - php artisan route:clear
- Fails if pod not found
```

---

## How to Add New Jobs

To add a new Jenkins job:

1. Create a new XML file in this directory (e.g., `my-new-job.xml`)
2. Add a new ConfigMap resource in `main.tf`:

```terraform
resource "kubernetes_config_map" "my_new_job_template" {
  count = var.create_jenkins_job ? 1 : 0
  
  metadata {
    name      = "my-new-job-template"
    namespace = "jenkins"
  }
  
  data = {
    "my-new-job.xml" = file("${path.module}/jobs-configuration/my-new-job.xml")
  }
}
```

3. Create a Kubernetes Job to create the Jenkins job (see examples in `main.tf`)

---

## File Structure

```
jobs-configuration/
├── README.md                          # This file
├── magic-ai-cicd-job.xml             # Main CI/CD pipeline template
├── magic-ai-logs-fetcher-job.xml     # Logs fetcher job
├── magic-ai-seeder-job.xml           # Laravel database seeder job
├── magic-ai-migrations-job.xml       # Laravel migrations job
└── magic-ai-cache-clear-job.xml      # Laravel cache clear job
```

---

## Notes

- XML files support Terraform template variables when used with `templatefile()`
- Use `file()` function for static XML content
- All jobs are created via Kubernetes Jobs that run Jenkins CLI
- Jobs are created in the `jenkins` namespace
