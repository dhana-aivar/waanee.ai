# Security Scan Pipeline

## Project Overview

The Security Scan Pipeline is a GitHub Actions workflow designed to automatically perform security vulnerability scanning on pull requests. This pipeline integrates multiple security scanning tools to ensure code quality and security compliance before code merges.

### Main Features
- **Automated Security Scanning**: Runs on every pull request to detect security vulnerabilities
- **Multi-Tool Integration**: Combines Bandit (Python security linter) and Checkov (Infrastructure as Code security scanner)
- **Conditional Execution**: Only runs on specific branch combinations to optimize CI/CD efficiency
- **Automated Reporting**: Posts scan results directly to pull requests for easy review
- **JSON Report Generation**: Creates structured reports for detailed analysis

### Typical Use Cases
- Pre-merge security validation for feature branches
- Infrastructure code security scanning (Terraform, CloudFormation)
- Python code security analysis
- Automated security compliance checks

## Pipeline Workflow Description

### Trigger Conditions
The pipeline is triggered on pull requests with the following conditions:
- **Event Types**: `opened`, `synchronize`, `reopened`
- **Branch Combinations**:
  - Feature branches (`feat/*`) → `development`
  - `development` → `stage`
  - `stage` → `main`

### Workflow Stages

#### 1. **Environment Setup**
```yaml
- uses: actions/checkout@v3
- name: Install Bandit and Checkov
  run: |
    pip install bandit checkov
```
- **Purpose**: Prepares the Ubuntu runner with necessary security scanning tools
- **Tools Installed**: Bandit (Python security linter), Checkov (IaC security scanner)

#### 2. **Bandit Security Scan**
```yaml
- name: Run Bandit
  run: bandit -r . -f json -o bandit-report.json || true
```
- **Purpose**: Scans Python code for common security issues
- **Scope**: Recursive scan of entire repository
- **Output**: JSON format report
- **Error Handling**: Continues execution even if vulnerabilities are found

#### 3. **Checkov Infrastructure Scan**
```yaml
- name: Run Checkov
  run: checkov -d . -o json > checkov-report.json || true
```
- **Purpose**: Scans Infrastructure as Code files (Terraform, CloudFormation, etc.)
- **Scope**: Directory-based scan
- **Output**: JSON format report
- **Error Handling**: Continues execution even if vulnerabilities are found

#### 4. **Report Generation**
```yaml
- name: Format Reports
  run: |
    echo "### Bandit Report" > report.md
    cat bandit-report.json >> report.md
    echo -e "\n---\n### Checkov Summary" >> report.md
    jq -r '
      .[] | select(.check_type == "terraform") | .summary |
      "Passed Checks: \(.passed)\nFailed Checks: \(.failed)\nSkipped Checks: \(.skipped)"
    ' checkov-report.json >> report.md
```
- **Purpose**: Formats scan results into a readable markdown report
- **Content**: 
  - Full Bandit scan results
  - Checkov summary with passed/failed/skipped checks
  - Structured for easy review

#### 5. **PR Comment Posting**
```yaml
- name: Post Security Scan Summary to PR
  uses: marocchino/sticky-pull-request-comment@v2
  with:
    path: report.md
```
- **Purpose**: Automatically posts scan results as a comment on the pull request
- **Feature**: Sticky comment that updates with each new scan

## Integration Guide

### Step 1: File Placement
Place the `security-scan.yml` file in your repository at:
```
.github/workflows/security-scan.yml
```

### Step 2: Configure Branch Strategy
Modify the conditional logic in the workflow to match your branch strategy:

```yaml
if: |
  (startsWith(github.head_ref, 'feat/') && github.base_ref == 'development') ||
  (github.head_ref == 'development' && github.base_ref == 'stage') ||
  (github.head_ref == 'stage' && github.base_ref == 'main')
```

**Customize for your workflow:**
- Replace `feat/` with your feature branch prefix
- Adjust branch names (`development`, `stage`, `main`) to match your workflow
- Add or remove branch combinations as needed

### Step 3: Configure Permissions
Ensure your repository has the required permissions:
```yaml
permissions:
  contents: read
  pull-requests: write
```

### Step 4: Customize Scan Scope
Modify scan commands based on your project structure:

**For Python-only projects:**
```yaml
- name: Run Bandit
  run: bandit -r ./src -f json -o bandit-report.json || true
```

**For specific IaC directories:**
```yaml
- name: Run Checkov
  run: checkov -d ./terraform -o json > checkov-report.json || true
```

### Automatic Execution
The pipeline runs automatically when:
- A pull request is opened
- New commits are pushed to a pull request
- A pull request is reopened

### Manual Execution
To run the pipeline manually:

1. **Via GitHub UI:**
   - Go to your repository's Actions tab
   - Select "Security Scan" workflow
   - Click "Run workflow"
   - Select the branch and click "Run workflow"

2. **Via GitHub CLI:**
   ```bash
   gh workflow run "Security Scan" --ref your-branch-name
   ```

### Trigger Conditions
The pipeline only executes when the branch combination matches the configured conditions. Ensure your pull requests follow the expected branch naming convention.



### Common Issues and Solutions

#### 1. **Pipeline Not Triggering**
- **Issue**: Pipeline doesn't run on pull requests
- **Solution**: Check branch naming and conditional logic in the `if` statement
- **Debug**: Add a simple job without conditions to test trigger

#### 2. **Permission Errors**
- **Issue**: `pull-requests: write` permission denied
- **Solution**: Ensure repository settings allow workflow to write to pull requests
- **Location**: Repository Settings → Actions → General → Workflow permissions

#### 3. **Tool Installation Failures**
- **Issue**: Bandit or Checkov installation fails
- **Solution**: Add Python version specification:
  ```yaml
  - name: Set up Python
    uses: actions/setup-python@v4
    with:
      python-version: '3.9'
  ```

#### 4. **Report Formatting Issues**
- **Issue**: JSON parsing errors in report generation
- **Solution**: Add error handling:
  ```yaml
  - name: Safe Report Generation
    run: |
      echo "### Security Report" > report.md
      if [ -f bandit-report.json ]; then
        cat bandit-report.json >> report.md
      else
        echo "No Bandit report generated" >> report.md
      fi
  ```

#### 5. **Comment Not Posting**
- **Issue**: Scan results not appearing in PR comments
- **Solution**: 
  - Check if `report.md` file exists
  - Verify `marocchino/sticky-pull-request-comment@v2` action is working
  - Ensure repository has proper permissions


## Workflow File Placement

### Correct Location
Place the workflow file at:
```
your-repository/
├── .github/
│   └── workflows/
│       └── security-scan.yml
```


### Security Best Practices
- Never commit sensitive information in workflow files
- Use GitHub Secrets for API keys and tokens
- Regularly update action versions for security patches
- Review and validate all third-party actions used

---

**Note**: This pipeline is designed for security scanning and should be used as part of a comprehensive security strategy. Regular manual security reviews and penetration testing should complement automated scanning. 