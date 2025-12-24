# PowerShell script to create Continue config.yaml and set up environment variables
# Run this script as Administrator for system-wide environment variables
# Or run as regular user for user-level environment variables

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [string]$LiteLLMApiKey,
    
    [Parameter(Mandatory=$false)]
    [switch]$UserScope = $true,
    
    [Parameter(Mandatory=$false)]
    [switch]$Force
)

# Color output functions
function Write-Success { param($Message) Write-Host $Message -ForegroundColor Green }
function Write-Info { param($Message) Write-Host $Message -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host $Message -ForegroundColor Yellow }
function Write-ErrorMsg { param($Message) Write-Host $Message -ForegroundColor Red }

Write-Info "`n=========================================="
Write-Info "Continue Config Setup Script"
Write-Info "=========================================="

# Determine Continue config directory based on OS
$continueConfigDir = Join-Path $env:USERPROFILE ".continue"
$configPath = Join-Path $continueConfigDir "config.yaml"

# Check if config already exists
if ((Test-Path $configPath) -and -not $Force) {
    Write-Warning "`nConfig file already exists at: $configPath"
    $response = Read-Host "Do you want to overwrite it? (y/N)"
    if ($response -notmatch '^[Yy]') {
        Write-Info "Operation cancelled. Use -Force parameter to overwrite without prompting."
        exit 0
    }
}

# Create Continue config directory if it doesn't exist
if (-not (Test-Path -Path $continueConfigDir)) {
    New-Item -ItemType Directory -Path $continueConfigDir -Force | Out-Null
    Write-Success "Created directory: $continueConfigDir"
}

# Prompt for API key if not provided
if (-not $LiteLLMApiKey) {
    Write-Info "`nPlease enter your LiteLLM API Key (or press Enter to skip):"
    $secureKey = Read-Host -AsSecureString
    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
    $LiteLLMApiKey = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR)
}

# Set environment variables
$envScope = if ($UserScope) { "User" } else { "Machine" }

if ($LiteLLMApiKey) {
    Write-Info "`nSetting environment variables..."
    try {
        [System.Environment]::SetEnvironmentVariable("LITELLM_API_KEY", $LiteLLMApiKey, $envScope)
        $env:LITELLM_API_KEY = $LiteLLMApiKey
        Write-Success "[OK] Set LITELLM_API_KEY environment variable ($envScope scope)"
    } catch {
        Write-ErrorMsg "Failed to set environment variable: $_"
        Write-Warning "You may need to run this script as Administrator for Machine scope"
    }
} else {
    Write-Warning "No API key provided. You'll need to set LITELLM_API_KEY manually."
}

# Define rules path
$rulesPath = "C:/Users/$env:USERNAME/OneDrive - Prime Solutions Group, Incorporated/Continue-Rules"

# Create the config.yaml content
$configContent = @"
%YAML 1.1
---
name: DevOps & IaC Config
version: 1.0.0
schema: v1

ollama_defaults: &ollama_defaults
  provider: ollama
  apiBase: http://skynet.psg-inc.net:11434
  contextLength: 32768
  roles:
    - chat
    - edit
    - apply

litellm_defaults: &litellm_defaults
  provider: openai
  apiBase: http://skynet.psg-inc.net:4000/v1
  apiKey: `${LITELLM_API_KEY}
  roles:
    - chat
    - edit
    - apply

models:
  - name: Claude Sonnet 4.5
    <<: *litellm_defaults
    model: us.anthropic.claude-sonnet-4-5-20250929-v1:0
    contextLength: 200000
    defaultCompletionOptions:
      temperature: 0.3
      maxTokens: 8000
    requestOptions:
      timeout: 120000
  
  - name: Claude Sonnet 4
    <<: *litellm_defaults
    model: us.anthropic.claude-sonnet-4-20250514-v1:0
    contextLength: 200000
    defaultCompletionOptions:
      temperature: 0.3
      maxTokens: 6000
  
  - name: Claude Haiku 4.5
    <<: *litellm_defaults
    model: us.anthropic.claude-haiku-4-5-20251001-v1:0
    contextLength: 200000
    defaultCompletionOptions:
      temperature: 0.2
      maxTokens: 2048

  - name: Qwen2.5-Coder 14B
    <<: *ollama_defaults
    model: qwen2.5-coder:14b
    defaultCompletionOptions:
      temperature: 0.2

  - name: Qwen2.5-Coder 7B Tools
    <<: *ollama_defaults
    model: hhao/qwen2.5-coder-tools:7b
    defaultCompletionOptions:
      temperature: 0.2
  
  - name: Granite3.3 8B
    <<: *ollama_defaults
    model: granite3.3:8b
    defaultCompletionOptions:
      temperature: 0.2
  
  - name: Llama3.1 8B
    <<: *ollama_defaults
    model: llama3.1:8b
    defaultCompletionOptions:
      temperature: 0.2
  
  - name: deepseek-r1:8b
    <<: *ollama_defaults
    model: deepseek-r1:8b
    defaultCompletionOptions:
      temperature: 0.2
  
  - name: CodeLlama 7b
    <<: *ollama_defaults
    model: codellama:7b
    roles:
      - chat
      - edit
    defaultCompletionOptions:
      temperature: 0.2

  - name: Qwen3 4B
    <<: *ollama_defaults
    model: qwen3:4b
    defaultCompletionOptions:
      temperature: 0.2
  
  - name: Qwen2.5-Coder 1.5B
    <<: *ollama_defaults
    model: qwen2.5-coder:1.5b-base
    roles:
      - autocomplete
    autocompleteOptions:
      debounceDelay: 100
      maxPromptTokens: 2048
      onlyMyCode: true
      useCache: true
      useRecentlyEdited: true
      useRecentlyOpened: true
      transform: true
    defaultCompletionOptions:
      temperature: 0.1

  - name: Litellm Embedding
    provider: openai
    model: text-embedding-3-small
    apiBase: http://skynet.psg-inc.net:4000/v1
    apiKey: `${LITELLM_API_KEY}
    contextLength: 8191
    roles:
      - embed
    embedOptions:
      maxChunkSize: 512
      maxBatchSize: 100
  
  - name: Ollama Embedding
    provider: ollama
    apiBase: http://skynet.psg-inc.net:11434
    model: nomic-embed-text
    contextLength: 8192
    roles:
      - embed
    embedOptions:
      maxChunkSize: 512
      maxBatchSize: 100

context:
  - provider: file
  - provider: code
  - provider: diff
  - provider: terminal
  - provider: problems
  - provider: folder

rules:
  - uses: file://$rulesPath/terraform.md
  - uses: file://$rulesPath/powershell.md
  - uses: file://$rulesPath/python.md
  - uses: file://$rulesPath/cloud-security.md
  - uses: file://$rulesPath/general.md

prompts:
  - name: tf-module
    description: Create a Terraform module
    invokable: true
    prompt: |
      Create a reusable Terraform module with the following structure:
      - variables.tf with descriptions and validation
      - main.tf with the core resources
      - outputs.tf with useful outputs
      - versions.tf with provider constraints
      - README.md with terraform-docs format
      - examples/ directory with usage examples
      
      Include proper tagging, naming conventions, and follow best practices
      for the specified cloud provider (AWS/Azure/GCP).
  
  - name: tf-review
    description: Review Terraform code
    invokable: true
    prompt: |
      Review this Terraform code for:
      - Security vulnerabilities and misconfigurations
      - Cost optimization opportunities
      - Best practices compliance
      - Proper use of variables and locals
      - Resource naming and tagging consistency
      - State management and locking
      - Provider version constraints
      - Potential race conditions or circular dependencies
      - Documentation completeness
      
      Provide specific, actionable recommendations.
  
  - name: tf-migrate
    description: Migrate Terraform resources
    invokable: true
    prompt: |
      Help me migrate these Terraform resources:
      - Generate terraform state mv commands if needed
      - Create import blocks for existing resources
      - Identify breaking changes between versions
      - Provide a safe migration plan with rollback steps
      - Check for deprecated arguments or resources
  
  - name: tf-optimize
    description: Optimize Terraform code
    invokable: true
    prompt: |
      Optimize this Terraform code by:
      - Reducing duplication with locals and modules
      - Improving resource dependencies
      - Simplifying complex expressions
      - Optimizing for_each and count usage
      - Consolidating similar resources
      - Improving readability and maintainability
  
  - name: tf-test
    description: Create Terraform tests
    invokable: true
    prompt: |
      Create comprehensive Terraform tests using terraform test:
      - Unit tests for individual resources
      - Integration tests for module functionality
      - Validation tests for input variables
      - Output verification tests
      - Edge case and error condition tests
  
  - name: ps-function
    description: Create PowerShell function
    invokable: true
    prompt: |
      Create a PowerShell advanced function with:
      - [CmdletBinding()] attribute
      - Proper parameter definitions with validation
      - Comment-based help
      - Error handling with try/catch
      - Verbose and debug output
      - Pipeline support if applicable
      - Follow approved verb-noun naming
  
  - name: ps-review
    description: Review PowerShell code
    invokable: true
    prompt: |
      Review this PowerShell code for:
      - PSScriptAnalyzer rule compliance
      - Proper error handling
      - Security best practices (no plain-text passwords)
      - Performance optimization
      - Readability and maintainability
      - Proper parameter validation
      - Comment-based help completeness
  
  - name: ps-ci
    description: Create PowerShell CI/CD pipeline
    invokable: true
    prompt: |
      Create a GitLab CI/CD pipeline for PowerShell that includes:
      - Pester unit tests
      - PSScriptAnalyzer linting
      - Code coverage reporting
      - Module publishing steps
      - Proper artifact handling
  
  - name: py-cli
    description: Create Python CLI tool
    invokable: true
    prompt: |
      Create a Python CLI tool using Click or argparse with:
      - Proper command structure and subcommands
      - Configuration file support
      - Logging with different verbosity levels
      - Error handling and user-friendly messages
      - Type hints throughout
      - Comprehensive docstrings
      - Unit tests with pytest
  
  - name: py-boto3
    description: Create AWS SDK (boto3) code
    invokable: true
    prompt: |
      Create Python code using boto3 that:
      - Uses proper error handling for AWS API calls
      - Implements retry logic with exponential backoff
      - Uses pagination for list operations
      - Includes type hints for AWS resources
      - Handles AWS credentials securely
      - Logs operations appropriately
      - Includes unit tests with moto mocking
  
  - name: aws-secure
    description: Review AWS security
    invokable: true
    prompt: |
      Review these AWS resources for security best practices:
      - IAM policies (least privilege)
      - Security group rules
      - S3 bucket policies and encryption
      - KMS key policies
      - Network ACLs and routing
      - CloudTrail and logging configuration
      - Encryption in transit and at rest
      - Public exposure risks
  
  - name: azure-secure
    description: Review Azure security
    invokable: true
    prompt: |
      Review these Azure resources for security best practices:
      - RBAC assignments
      - Network Security Groups
      - Azure Policy compliance
      - Key Vault configuration
      - Storage account access
      - Managed Identity usage
      - Private endpoints
      - Diagnostic settings and logging
  
  - name: gcp-secure
    description: Review GCP security
    invokable: true
    prompt: |
      Review these GCP resources for security best practices:
      - IAM policies and service accounts
      - VPC firewall rules
      - Organization policies
      - Secret Manager usage
      - Cloud KMS configuration
      - Workload Identity for GKE
      - VPC Service Controls
      - Cloud Audit Logs configuration
  
  - name: gitlab-pipeline
    description: Create GitLab CI/CD pipeline
    invokable: true
    prompt: |
      Create a GitLab CI/CD pipeline for Terraform that includes:
      - Validation stage (terraform fmt, validate, tflint)
      - Plan stage with artifact storage
      - Apply stage with manual approval for production
      - Proper use of YAML anchors for DRY
      - Environment-specific variables
      - State locking checks
      - Security scanning (SAST, secret detection)
      - Cost estimation integration (Infracost)
  
  - name: gitlab-secure
    description: Secure GitLab pipeline
    invokable: true
    prompt: |
      Review and enhance this GitLab CI/CD pipeline for security:
      - Use of CI/CD variables for secrets
      - Proper SAST and secret detection
      - Dependency scanning
      - Container scanning if applicable
      - Approval requirements for production
      - Protected branches and tags
      - Audit logging
      - Artifact security
  
  - name: doc-arch
    description: Document architecture
    invokable: true
    prompt: |
      Create comprehensive architecture documentation including:
      - High-level architecture diagram (in Mermaid format)
      - Component descriptions and responsibilities
      - Data flow diagrams
      - Security controls
      - Disaster recovery plan
      - Scaling considerations
      - Cost breakdown
      - Operational runbooks
  
  - name: troubleshoot
    description: Troubleshoot infrastructure issue
    invokable: true
    prompt: |
      Help troubleshoot this infrastructure issue by:
      - Analyzing error messages and logs
      - Identifying potential root causes
      - Suggesting diagnostic commands
      - Providing step-by-step resolution steps
      - Recommending preventive measures
      - Documenting the issue for future reference
  
  - name: cost-optimize
    description: Optimize cloud costs
    invokable: true
    prompt: |
      Analyze these cloud resources for cost optimization:
      - Right-sizing recommendations
      - Reserved instance opportunities
      - Unused or underutilized resources
      - Storage lifecycle policies
      - Data transfer optimization
      - Alternative service options
      - Provide estimated savings for each recommendation

docs:
  - name: Terraform Registry
    startUrl: https://registry.terraform.io/browse/providers
  - name: Terraform Language
    startUrl: https://developer.hashicorp.com/terraform/language
  - name: AWS Terraform Provider
    startUrl: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
  - name: AWS Documentation
    startUrl: https://docs.aws.amazon.com/
  - name: AWS CLI Reference
    startUrl: https://docs.aws.amazon.com/cli/
  - name: Azure Terraform Provider
    startUrl: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs
  - name: Azure Documentation
    startUrl: https://docs.microsoft.com/en-us/azure/
  - name: Azure CLI Reference
    startUrl: https://docs.microsoft.com/en-us/cli/azure/
  - name: GCP Terraform Provider
    startUrl: https://registry.terraform.io/providers/hashicorp/google/latest/docs
  - name: GCP Documentation
    startUrl: https://cloud.google.com/docs
  - name: gcloud CLI Reference
    startUrl: https://cloud.google.com/sdk/gcloud/reference
  - name: PowerShell Documentation
    startUrl: https://docs.microsoft.com/en-us/powershell/
  - name: PowerShell Gallery
    startUrl: https://www.powershellgallery.com/
  - name: Python Documentation
    startUrl: https://docs.python.org/3/
  - name: Boto3 Documentation
    startUrl: https://boto3.amazonaws.com/v1/documentation/api/latest/index.html
  - name: Azure SDK for Python
    startUrl: https://docs.microsoft.com/en-us/azure/developer/python/
  - name: GitLab CI/CD
    startUrl: https://docs.gitlab.com/ee/ci/
  - name: GitLab Terraform Integration
    startUrl: https://docs.gitlab.com/ee/user/infrastructure/

tabCompletionEnabledModels:
  - Qwen2.5-Coder 1.5B
"@

# Write the config file
try {
    Set-Content -Path $configPath -Value $configContent -Encoding UTF8 -Force
    Write-Success "`n[OK] Created config.yaml at: $configPath"
} catch {
    Write-ErrorMsg "Failed to create config file: $_"
    exit 1
}

# Display summary
Write-Info "`n=========================================="
Write-Info "Setup Complete!"
Write-Info "=========================================="

Write-Success "`nConfiguration file created:"
Write-Host "  Location: $configPath" -ForegroundColor White

if ($LiteLLMApiKey) {
    Write-Success "`nEnvironment variable set:"
    Write-Host "  LITELLM_API_KEY ($envScope scope)" -ForegroundColor White
    Write-Warning "`n  Note: You may need to restart your IDE for the environment variable to take effect."
} else {
    Write-Warning "`nNo API key was set. To set it manually, run:"
    Write-Host '  [System.Environment]::SetEnvironmentVariable("LITELLM_API_KEY", "your-api-key-here", "User")' -ForegroundColor Gray
}

Write-Info "`nRules files location:"
Write-Host "  $rulesPath" -ForegroundColor White

Write-Info "`nNext steps:"
Write-Host "  1. Restart your IDE (VS Code or JetBrains) to load the new configuration" -ForegroundColor White
Write-Host "  2. Ensure the rules files exist at the path above" -ForegroundColor White
Write-Host "  3. Verify Continue loads successfully" -ForegroundColor White
Write-Host "  4. Test a prompt to confirm everything works" -ForegroundColor White

Write-Info "`nTo verify your environment variable:"
Write-Host '  Get-ChildItem Env:LITELLM_API_KEY' -ForegroundColor Gray

Write-Info "`n=========================================="