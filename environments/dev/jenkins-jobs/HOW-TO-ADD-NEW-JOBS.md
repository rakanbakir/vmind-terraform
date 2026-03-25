# How to Add New Jenkins Jobs

This guide explains how to add new Jenkins jobs to this Terraform-managed infrastructure.

## Overview

The system uses a **configuration-driven approach** where:
1. Job definitions are centralized in `locals.tf`
2. Job XML templates are stored in `jobs-configuration/`
3. Terraform automatically creates ConfigMaps and Kubernetes Jobs to provision Jenkins jobs

## Quick Start - Adding a New Job

### Step 1: Create the Job XML File

Create your Jenkins job XML in `jobs-configuration/`:

```bash
cd jobs-configuration/
touch my-new-job.xml
```

**Example: Simple Pipeline Job**

```xml
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job@2.40">
  <description>My new Jenkins job - does something useful</description>
  <keepDependencies>false</keepDependencies>
  <properties>
    <org.jenkinsci.plugins.workflow.job.properties.DisableConcurrentBuildsJobProperty/>
    <org.jenkinsci.plugins.workflow.job.properties.DiscardOldBuildsJobProperty>
      <strategy class="hudson.tasks.LogRotator">
        <daysToKeep>7</daysToKeep>
        <numToKeep>20</numToKeep>
        <artifactDaysToKeep>-1</artifactDaysToKeep>
        <artifactNumToKeep>-1</artifactNumToKeep>
      </strategy>
    </org.jenkinsci.plugins.workflow.job.properties.DiscardOldBuildsJobProperty>
  </properties>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition" plugin="workflow-cps@2.92">
    <script><![CDATA[
pipeline {
    agent {
        kubernetes {
            namespace 'jenkins-agents'
            yaml """
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins-agent
  containers:
  - name: kubectl
    image: alpine/kubectl:1.34.1
    command:
    - cat
    tty: true
"""
        }
    }

    stages {
        stage('My Stage') {
            steps {
                container('kubectl') {
                    sh '''
                    echo "Hello from my new job!"
                    kubectl version --client
                    '''
                }
            }
        }
    }
}
]]></script>
    <sandbox>true</sandbox>
  </definition>
  <triggers/>
  <disabled>false</disabled>
</flow-definition>
```

### Step 2: Add Job Definition to `locals.tf`

Open `locals.tf` and add your job to the `jenkins_jobs` map:

```terraform
locals {
  jenkins_jobs = {
    # ... existing jobs ...
    
    "my-new-job" = {
      xml_file      = "my-new-job.xml"           # File from jobs-configuration/
      configmap_key = "my-new-job.xml"            # Key in ConfigMap
      description   = "My new Jenkins job"        # Description
      use_template  = false                       # Set to true if using Terraform variables
      template_vars = {}                          # Add variables if use_template = true
    }
  }
}
```

### Step 3: Apply Terraform

```bash
terraform plan -var-file=jenkins-dev.tfvars
terraform apply -var-file=jenkins-dev.tfvars
```

**What happens:**
1. Terraform creates a ConfigMap with your job XML
2. Terraform creates a Kubernetes Job that runs Jenkins CLI
3. The Kubernetes Job creates/updates the Jenkins job named `my-new-job`

### Step 4: Verify in Jenkins

1. Open Jenkins UI
2. Look for a job named `my-new-job`
3. Run the job to test

---

## Advanced: Using Terraform Template Variables

If you want to parameterize your job XML with environment-specific values:

### Step 1: Create XML with Template Variables

In `jobs-configuration/my-templated-job.xml`:

```xml
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job@2.40">
  <description>${job_description}</description>
  <!-- ... -->
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition">
    <scm class="hudson.plugins.git.GitSCM">
      <userRemoteConfigs>
        <hudson.plugins.git.UserRemoteConfig>
          <url>${git_repository_url}</url>
          <credentialsId>bitbucket-credentials</credentialsId>
        </hudson.plugins.git.UserRemoteConfig>
      </userRemoteConfigs>
      <branches>
        <hudson.plugins.git.BranchSpec>
          <name>*/${git_branch}</name>
        </hudson.plugins.git.BranchSpec>
      </branches>
    </scm>
    <scriptPath>${jenkinsfile_path}</scriptPath>
  </definition>
</flow-definition>
```

### Step 2: Add Job with Template Variables

In `locals.tf`:

```terraform
"my-templated-job" = {
  xml_file      = "my-templated-job.xml"
  configmap_key = "my-templated-job.xml"
  description   = "Templated job from Git"
  use_template  = true                          # Enable templating
  template_vars = {                             # Define variables
    job_description    = "My templated pipeline"
    git_repository_url = "https://bitbucket.org/myorg/myrepo.git"
    git_branch        = "main"
    jenkinsfile_path  = "Jenkinsfile"
  }
}
```

### Step 3: Apply

```bash
terraform apply -var-file=jenkins-dev.tfvars
```

---

## Job Examples

### Example 1: Kubectl Command Job

**Use case:** Run kubectl commands in the cluster

```xml
<!-- jobs-configuration/kubectl-exec-job.xml -->
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job@2.40">
  <description>Execute kubectl commands</description>
  <properties>
    <hudson.model.ParametersDefinitionProperty>
      <parameterDefinitions>
        <hudson.model.StringParameterDefinition>
          <name>KUBECTL_COMMAND</name>
          <description>kubectl command to run</description>
          <defaultValue>get pods -A</defaultValue>
        </hudson.model.StringParameterDefinition>
      </parameterDefinitions>
    </hudson.model.ParametersDefinitionProperty>
  </properties>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition">
    <script><![CDATA[
pipeline {
    agent {
        kubernetes {
            namespace 'jenkins-agents'
            yaml """
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins-agent
  containers:
  - name: kubectl
    image: alpine/kubectl:1.34.1
    command: ['cat']
    tty: true
"""
        }
    }
    stages {
        stage('Execute kubectl') {
            steps {
                container('kubectl') {
                    sh "kubectl \${KUBECTL_COMMAND}"
                }
            }
        }
    }
}
]]></script>
    <sandbox>true</sandbox>
  </definition>
</flow-definition>
```

In `locals.tf`:
```terraform
"kubectl-exec" = {
  xml_file      = "kubectl-exec-job.xml"
  configmap_key = "kubectl-exec-job.xml"
  description   = "Execute kubectl commands"
  use_template  = false
  template_vars = {}
}
```

### Example 2: Multi-Container Job

**Use case:** Job with multiple containers (kubectl + docker)

```xml
<!-- jobs-configuration/multi-container-job.xml -->
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job@2.40">
  <description>Multi-container pipeline</description>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition">
    <script><![CDATA[
pipeline {
    agent {
        kubernetes {
            namespace 'jenkins-agents'
            yaml """
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins-agent
  containers:
  - name: kubectl
    image: alpine/kubectl:1.34.1
    command: ['cat']
    tty: true
  - name: docker
    image: docker:24-dind
    command: ['cat']
    tty: true
    securityContext:
      privileged: true
"""
        }
    }
    stages {
        stage('Kubectl Task') {
            steps {
                container('kubectl') {
                    sh 'kubectl version --client'
                }
            }
        }
        stage('Docker Task') {
            steps {
                container('docker') {
                    sh 'docker version'
                }
            }
        }
    }
}
]]></script>
    <sandbox>true</sandbox>
  </definition>
</flow-definition>
```

### Example 3: Git SCM Pipeline Job

**Use case:** Pipeline that pulls Jenkinsfile from Git

```xml
<!-- jobs-configuration/git-pipeline-job.xml -->
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job@2.40">
  <description>Pipeline from Git - ${environment}</description>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition">
    <scm class="hudson.plugins.git.GitSCM">
      <userRemoteConfigs>
        <hudson.plugins.git.UserRemoteConfig>
          <url>${git_repository_url}</url>
          <credentialsId>bitbucket-credentials</credentialsId>
        </hudson.plugins.git.UserRemoteConfig>
      </userRemoteConfigs>
      <branches>
        <hudson.plugins.git.BranchSpec>
          <name>*/${git_branch}</name>
        </hudson.plugins.git.BranchSpec>
      </branches>
    </scm>
    <scriptPath>${jenkinsfile_path}</scriptPath>
    <lightweight>true</lightweight>
  </definition>
  <triggers>
    <hudson.triggers.SCMTrigger>
      <spec>H/5 * * * *</spec>
    </hudson.triggers.SCMTrigger>
  </triggers>
</flow-definition>
```

In `locals.tf`:
```terraform
"my-git-pipeline" = {
  xml_file      = "git-pipeline-job.xml"
  configmap_key = "git-pipeline-job.xml"
  description   = "Pipeline from Git"
  use_template  = true
  template_vars = {
    git_repository_url = "https://bitbucket.org/myorg/myrepo.git"
    git_branch        = "develop"
    jenkinsfile_path  = "Jenkinsfile"
    environment       = "dev"
  }
}
```

---

## Configuration Reference

### Job Definition Schema

```terraform
"job-name" = {
  xml_file      = string    # Required: Filename in jobs-configuration/
  configmap_key = string    # Required: Key in ConfigMap (usually same as xml_file)
  description   = string    # Required: Human-readable description
  use_template  = bool      # Required: true = use templatefile(), false = use file()
  template_vars = map       # Required: Variables for templating (use {} if none)
}
```

### When to Use `use_template`

| Scenario | use_template | template_vars |
|----------|--------------|---------------|
| Static job, no variables | `false` | `{}` |
| Environment-specific values | `true` | `{ env = "dev", ... }` |
| Git repo/branch varies | `true` | `{ git_url = "...", ... }` |
| Different per deployment | `true` | `{ namespace = "...", ... }` |

---

## Important Notes

### 1. Shell Variable Escaping

In XML CDATA blocks with shell scripts:
- **Jenkins Groovy variables**: Use `${VAR}` or `\${VAR}` if use_template=true
- **Shell variables**: Use `\$VAR` to prevent Terraform interpolation
- **Example**:
  ```groovy
  sh '''
  POD=\$(kubectl get pods)     # Shell variable - escaped $
  echo "Environment: ${ENV}"    # Jenkins parameter - not escaped if use_template=false
  '''
  ```

### 2. Job Naming

- Job names in `locals.tf` become the Jenkins job name
- Use lowercase and hyphens: `my-app-deploy` ✅
- Avoid underscores in job names: `my_app_deploy` ❌ (use hyphens instead)

### 3. Updates vs Creates

The Kubernetes Job that provisions Jenkins jobs uses:
```bash
create-job || update-job
```

This means:
- First run: Creates the job
- Subsequent runs: Updates the job if XML changes
- Safe to run multiple times

### 4. Job Dependencies

If your job needs:
- **Git credentials**: Ensure `bitbucket-credentials` exists in Jenkins
- **Kubernetes permissions**: The `jenkins-agent` service account has cluster-admin
- **Container images**: Ensure images are accessible from the cluster

---

## Troubleshooting

### Job Not Appearing in Jenkins

1. Check Kubernetes Job logs:
   ```bash
   kubectl logs -n jenkins -l job-name=create-my-new-job
   ```

2. Check ConfigMap was created:
   ```bash
   kubectl get configmap -n jenkins | grep my-new-job
   ```

3. Verify Jenkins is accessible:
   ```bash
   kubectl get pods -n jenkins
   kubectl logs -n jenkins <jenkins-pod>
   ```

### Job Creation Fails

Common errors:
- **Authentication failed**: Check `jenkins_admin_username` and `jenkins_admin_password` in `jenkins-dev.tfvars`
- **Job already exists**: This is OK, it will update instead
- **Invalid XML**: Validate XML syntax before applying

### Template Variable Not Substituting

Check:
1. `use_template = true` in `locals.tf`
2. Variable is in `template_vars` map
3. Variable syntax is `${variable_name}` (not `$variable_name`)

---

## Complete Workflow Example

**Goal:** Add a job that restarts pods in a specific namespace

### 1. Create XML

`jobs-configuration/restart-pods-job.xml`:
```xml
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job@2.40">
  <description>Restart pods in ${target_namespace}</description>
  <properties>
    <hudson.model.ParametersDefinitionProperty>
      <parameterDefinitions>
        <hudson.model.StringParameterDefinition>
          <name>DEPLOYMENT_NAME</name>
          <description>Deployment to restart</description>
          <defaultValue>${default_deployment}</defaultValue>
        </hudson.model.StringParameterDefinition>
      </parameterDefinitions>
    </hudson.model.ParametersDefinitionProperty>
  </properties>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition">
    <script><![CDATA[
pipeline {
    agent {
        kubernetes {
            namespace 'jenkins-agents'
            yaml """
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins-agent
  containers:
  - name: kubectl
    image: alpine/kubectl:1.34.1
    command: ['cat']
    tty: true
"""
        }
    }
    stages {
        stage('Restart Deployment') {
            steps {
                container('kubectl') {
                    sh """
                    echo "Restarting deployment: \${DEPLOYMENT_NAME} in namespace: ${target_namespace}"
                    kubectl rollout restart deployment/\${DEPLOYMENT_NAME} -n ${target_namespace}
                    kubectl rollout status deployment/\${DEPLOYMENT_NAME} -n ${target_namespace}
                    """
                }
            }
        }
    }
}
]]></script>
    <sandbox>true</sandbox>
  </definition>
</flow-definition>
```

### 2. Add to `locals.tf`

```terraform
locals {
  jenkins_jobs = {
    # ... existing jobs ...
    
    "restart-pods" = {
      xml_file      = "restart-pods-job.xml"
      configmap_key = "restart-pods-job.xml"
      description   = "Restart deployments"
      use_template  = true
      template_vars = {
        target_namespace   = "test"
        default_deployment = "magic-ai-dev"
      }
    }
  }
}
```

### 3. Apply

```bash
terraform plan -var-file=jenkins-dev.tfvars
terraform apply -var-file=jenkins-dev.tfvars
```

### 4. Test in Jenkins

1. Go to Jenkins → `restart-pods`
2. Click "Build with Parameters"
3. Enter deployment name (or use default `magic-ai-dev`)
4. Click "Build"
5. Check console output

---

## Best Practices

1. **Start Simple**: Begin with static jobs (`use_template = false`)
2. **Test Locally**: Create job XML manually in Jenkins first, then export and adapt
3. **Use Parameters**: Jenkins build parameters are better than hardcoded values
4. **Version Control**: Commit all XML files and `locals.tf` changes
5. **Descriptive Names**: Use clear job names like `app-name-action` (e.g., `magic-ai-migrations`)
6. **Add Comments**: Document complex jobs in XML and `locals.tf`
7. **Keep It DRY**: If multiple jobs share logic, use template variables

---

## Need Help?

- **Example jobs**: See `jobs-configuration/README.md`
- **Existing patterns**: Review existing job definitions in `locals.tf`
- **Jenkins docs**: https://www.jenkins.io/doc/book/pipeline/
- **Kubernetes agent**: https://plugins.jenkins.io/kubernetes/

---

## Summary

**To add a new job:**
1. Create XML in `jobs-configuration/`
2. Add entry to `locals.tf` → `jenkins_jobs` map
3. Run `terraform apply -var-file=jenkins-dev.tfvars`
4. Check Jenkins UI for new job

That's it! 🎉
