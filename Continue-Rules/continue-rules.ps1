# PowerShell script to create Continue rules files
# Run this script from any location

# Define the base path
$rulesPath = "C:\Users\jamesemling\OneDrive - Prime Solutions Group, Incorporated\Continue-Rules"

# Create the directory if it doesn't exist
if (-not (Test-Path -Path $rulesPath)) {
    New-Item -ItemType Directory -Path $rulesPath -Force | Out-Null
    Write-Host "Created directory: $rulesPath" -ForegroundColor Green
} else {
    Write-Host "Directory already exists: $rulesPath" -ForegroundColor Yellow
}

# Create terraform.md
$terraformContent = @'
---
name: Terraform Best Practices
---

# Terraform Rules

## General
- Use Terraform version constraints in required_version blocks
- Always use remote state with state locking enabled
- Organize Terraform code with clear separation: variables.tf, main.tf, outputs.tf, versions.tf

## Code Quality
- Use terraform-docs format for module documentation
- Prefer using data sources over hardcoded values
- Use locals for computed values and complex expressions
- Always include provider version constraints

## Variables & Outputs
- Use meaningful variable descriptions and validation rules
- Document all outputs and their usage

## Resources
- Tag all resources consistently with at minimum: Name, Environment, ManagedBy, Project
- Use terraform fmt formatting standards
- Use dynamic blocks sparingly and only when truly necessary
- Always include lifecycle blocks when appropriate (prevent_destroy, ignore_changes)
- Use depends_on only when implicit dependencies aren't sufficient

## AWS-Specific
- Follow AWS Well-Architected Framework principles
- Use AWS-managed policies when possible
- Enable encryption at rest and in transit by default
- Use VPC endpoints for AWS services when possible
- Implement proper security group rules (least privilege)
- Use AWS Systems Manager Parameter Store or Secrets Manager for sensitive data
- Enable CloudTrail and VPC Flow Logs for audit trails

## Azure-Specific
- Follow Azure naming conventions and abbreviations
- Use Azure Resource Manager (ARM) locks for critical resources
- Use Managed Identities instead of service principals when possible
- Use Azure Key Vault for secrets management
- Implement proper RBAC with Azure AD
- Use resource groups logically by lifecycle and ownership

## GCP-Specific
- Follow Google Cloud naming conventions
- Use GCP Organization policies for governance
- Use Workload Identity for GKE workloads
- Use Secret Manager for sensitive data
- Implement VPC Service Controls for security perimeters
- Use proper project structure and folder hierarchy
'@

Set-Content -Path "$rulesPath\terraform.md" -Value $terraformContent -Encoding UTF8
Write-Host "Created: terraform.md" -ForegroundColor Green

# Create powershell.md
$powershellContent = @'
---
name: PowerShell Best Practices
---

# PowerShell Rules

## Naming & Style
- Use approved PowerShell verbs (Get, Set, New, Remove, etc.)
- Follow PowerShell naming conventions (PascalCase for functions, $camelCase for variables)
- Use PSScriptAnalyzer recommended practices

## Functions
- Use advanced function syntax with CmdletBinding
- Include proper parameter validation
- Include comment-based help for all functions
- Use Write-Verbose and Write-Debug for logging

## Error Handling
- Implement proper error handling with try/catch/finally
- Use appropriate ErrorAction preferences

## Performance & Readability
- Use splatting for commands with many parameters
- Prefer pipeline input over loops when possible
- Use foreach-object for pipeline processing

## Security
- Never store passwords in plain text
- Use SecureString for sensitive data
- Validate all user input
- Use least privilege when executing commands
'@

Set-Content -Path "$rulesPath\powershell.md" -Value $powershellContent -Encoding UTF8
Write-Host "Created: powershell.md" -ForegroundColor Green

# Create python.md
$pythonContent = @'
---
name: Python Best Practices
---

# Python Rules

## Style & Formatting
- Follow PEP 8 style guide
- Use type hints for function parameters and returns
- Prefer f-strings for string formatting
- Use meaningful variable and function names

## Documentation
- Include docstrings for all functions and classes (Google or NumPy style)
- Use logging module instead of print statements
- Document complex logic with inline comments

## Best Practices
- Use context managers (with statements) for resource handling
- Implement proper exception handling
- Use virtual environments for dependency isolation
- Prefer pathlib over os.path for file operations

## AWS SDK (boto3)
- Use proper error handling for AWS API calls
- Implement retry logic with exponential backoff
- Use pagination for list operations
- Handle AWS credentials securely
- Log operations appropriately
- Include type hints for AWS resources

## Azure SDK
- Use DefaultAzureCredential for authentication
- Implement proper error handling for Azure operations
- Use async clients when possible for better performance
- Log all API interactions

## GCP SDK
- Use Application Default Credentials
- Implement proper error handling
- Use client libraries instead of REST APIs when available
- Follow Google Cloud Python SDK best practices
'@

Set-Content -Path "$rulesPath\python.md" -Value $pythonContent -Encoding UTF8
Write-Host "Created: python.md" -ForegroundColor Green

# Create cloud-security.md
$cloudSecurityContent = @'
---
name: Cloud Security Rules
---

# Security & Compliance Rules

## Secrets Management
- Never commit secrets, API keys, or passwords to version control
- Use .gitignore to exclude sensitive files (.tfvars, .env, .aws/credentials, etc.)
- Use proper secret management services:
  - AWS: Secrets Manager or Systems Manager Parameter Store
  - Azure: Key Vault
  - GCP: Secret Manager
- Rotate credentials regularly
- Use short-lived credentials when possible

## Access Control
- Implement least privilege access for all resources
- Enable MFA for production access
- Use managed identities/service accounts instead of long-lived credentials
- Regularly audit and remove unused permissions
- Use role-based access control (RBAC)

## Network Security
- Implement network segmentation and firewall rules
- Use private endpoints/service endpoints when possible
- Enable encryption in transit and at rest by default
- Restrict public access to resources
- Use VPN or private connectivity for sensitive operations

## Monitoring & Compliance
- Enable audit logging:
  - AWS: CloudTrail, VPC Flow Logs
  - Azure: Activity Logs, NSG Flow Logs
  - GCP: Cloud Audit Logs, VPC Flow Logs
- Set up alerting for security events
- Scan for secrets and vulnerabilities in CI/CD pipelines
- Document security exceptions and their justifications
- Implement security scanning tools (SAST, DAST, SCA)

## Data Protection
- Encrypt data at rest and in transit
- Use customer-managed encryption keys when required
- Implement backup and disaster recovery procedures
- Follow data residency and compliance requirements
- Implement data lifecycle policies
'@

Set-Content -Path "$rulesPath\cloud-security.md" -Value $cloudSecurityContent -Encoding UTF8
Write-Host "Created: cloud-security.md" -ForegroundColor Green

# Create general.md
$generalContent = @'
---
name: General DevOps Rules
---

# General DevOps & IaC Rules

## Infrastructure as Code
- Always follow Infrastructure as Code best practices
- Use descriptive resource names that indicate purpose and environment
- Include comprehensive comments explaining complex logic
- Ensure idempotency in all automation scripts
- Version control all infrastructure code

## Version Control
- Use meaningful commit messages following conventional commits format
- Create feature branches for changes
- Require code reviews for production changes
- Use .gitignore to exclude generated files and secrets
- Tag releases appropriately

## CI/CD with GitLab
- Implement proper CI/CD stages: validate, plan, apply/deploy
- Use GitLab CI/CD variables for sensitive data
- Implement manual approval gates for production deployments
- Use artifacts and cache appropriately
- Include job dependencies and needs for optimization
- Use rules or only/except for conditional job execution
- Implement proper SAST, secret detection, and dependency scanning
- Use YAML anchors to reduce duplication in .gitlab-ci.yml

## Documentation
- Include README.md with:
  - Architecture diagrams and setup instructions
  - Prerequisites and dependencies
  - Configuration instructions
  - Usage examples
- Document all input variables and their purpose
- Document all outputs and their usage
- Include troubleshooting sections for common issues
- Maintain CHANGELOG.md for version history
- Document disaster recovery and backup procedures

## Testing
- Write unit tests for automation scripts
- Implement integration tests for infrastructure
- Test infrastructure changes in non-production environments first
- Use terraform validate and terraform plan before applying
- Implement automated testing in CI/CD pipelines

## Operational Excellence
- Implement proper logging and monitoring
- Set up alerting for critical issues
- Document runbooks for common operations
- Implement automated backups
- Plan for disaster recovery
- Regularly review and update infrastructure
- Track and optimize cloud costs
'@

Set-Content -Path "$rulesPath\general.md" -Value $generalContent -Encoding UTF8
Write-Host "Created: general.md" -ForegroundColor Green

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "All rules files created successfully!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "`nLocation: $rulesPath" -ForegroundColor White
Write-Host "`nFiles created:" -ForegroundColor White
Write-Host "  - terraform.md" -ForegroundColor White
Write-Host "  - powershell.md" -ForegroundColor White
Write-Host "  - python.md" -ForegroundColor White
Write-Host "  - cloud-security.md" -ForegroundColor White
Write-Host "  - general.md" -ForegroundColor White
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "  1. Update your config.yaml with the rules paths" -ForegroundColor White
Write-Host "  2. Reload Continue or restart your IDE" -ForegroundColor White
Write-Host "  3. Verify the rules are loaded in Continue settings" -ForegroundColor White