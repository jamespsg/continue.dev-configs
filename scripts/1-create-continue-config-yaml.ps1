# PowerShell script to create Continue config.yaml for Ollama
# Run this script from any location

[CmdletBinding()]
param(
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
Write-Info "Continue Ollama Config Setup Script"
Write-Info "=========================================="

# Determine Continue config directory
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

# Define rules path
$rulesPath = "$env:USERPROFILE\Continue-Rules"

# Create the config.yaml content
$configContent = @"
%YAML 1.1
---
name: DevOps & IaC Config (Ollama)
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

models:
  - name: Qwen2.5-Coder 7B Tools
    <<: *ollama_defaults
    model: hhao/qwen2.5-coder-tools:7b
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

  - name: py-debug
    description: Debug Python code for bugs and issues
    invokable: true
    prompt: |
      Analyze this Python code for potential bugs, edge cases, and runtime errors. Identify:
      - Logic errors and incorrect assumptions
      - Off-by-one errors and boundary conditions
      - Type mismatches and None handling
      - Resource leaks (unclosed files, connections)
      - Infinite loops or performance issues
      - Suggest specific fixes with explanations

  - name: py-trace
    description: Add Python debugging and tracing
    invokable: true
    prompt: |
      Add comprehensive logging and debug statements to help trace execution flow. Include:
      - Entry/exit logging for all functions with parameters
      - Debug logging at decision points (if/else branches)
      - Structured logging with context information
      - Timing information for performance analysis
      - Exception logging with stack traces
      - Follow Python logging best practices

  - name: py-security
    description: Security review of Python code
    invokable: true
    prompt: |
      Perform a comprehensive security review of this Python code. Identify:
      - SQL injection vulnerabilities
      - Command injection and os.system usage
      - Hardcoded secrets, API keys, passwords
      - Insecure deserialization (pickle, yaml)
      - Path traversal vulnerabilities
      - Missing input validation
      - Insecure cryptography usage
      - Dependency vulnerabilities
      - OWASP Top 10 issues
      Suggest secure implementations for each issue.

  - name: py-test
    description: Generate Python test cases
    invokable: true
    prompt: |
      Generate comprehensive unit test cases using pytest. Create tests for:
      - Happy path scenarios with valid inputs
      - Edge cases and boundary conditions
      - Error conditions and exception handling
      - Invalid input types and formats
      - Return value verification
      - Mock external dependencies appropriately
      - Include pytest fixtures for setup/teardown
      - Use parameterized tests for multiple scenarios
      - Aim for 80%+ code coverage

  - name: py-docstring
    description: Generate Python docstrings
    invokable: true
    prompt: |
      Generate comprehensive docstrings (Google or NumPy style) for all functions and classes. Include:
      - Clear description of what the function does
      - Args section with types and descriptions
      - Returns section with type and description
      - Raises section for exceptions
      - Usage examples in docstring
      - Type hints in function signature
      - Notes or warnings if relevant

  - name: py-lint
    description: Review Python code quality
    invokable: true
    prompt: |
      Review this Python code for quality issues and improvements. Check for:
      - PEP 8 compliance (naming, spacing, line length)
      - Missing or incomplete type hints
      - Code complexity and cyclomatic complexity
      - Unreachable code or dead branches
      - Unused imports or variables
      - Magic numbers that should be constants
      - Functions that are too long or complex
      - Missing docstrings
      - Suggest refactoring for maintainability

  - name: py-refactor
    description: Refactor Python code
    invokable: true
    prompt: |
      Suggest comprehensive refactoring improvements for this Python code:
      - Extract methods to reduce function size and complexity
      - Consolidate duplicate code patterns
      - Replace loops with comprehensions where appropriate
      - Use more Pythonic patterns and idioms
      - Improve variable naming for clarity
      - Reduce nesting levels
      - Use context managers for resource handling
      - Apply design patterns where beneficial
      - Simplify complex conditional logic

  - name: py-perf
    description: Optimize Python performance
    invokable: true
    prompt: |
      Identify performance bottlenecks and suggest optimizations:
      - Suggest profiling approaches and tools
      - Identify O(n²) or worse complexity issues
      - Recommend caching strategies (memoization, lru_cache)
      - Suggest appropriate data structures (set vs list, dict lookups)
      - Identify unnecessary object creation
      - Recommend generator usage for large datasets
      - Suggest asyncio/threading for I/O operations
      - Provide timing comparisons for optimizations

  - name: py-async
    description: Convert Python code to async/await
    invokable: true
    prompt: |
      Convert this synchronous Python code to async/await patterns:
      - Identify blocking I/O operations (API calls, file I/O, database queries)
      - Use appropriate async libraries (aiohttp, asyncpg, etc.)
      - Implement proper exception handling for async code
      - Use asyncio.gather or TaskGroup for concurrent operations
      - Add timeouts to prevent hanging
      - Maintain backward compatibility if needed
      - Include proper resource cleanup

  - name: py-boto3-review
    description: Review boto3 AWS code
    invokable: true
    prompt: |
      Review this boto3 code for proper AWS best practices:
      - Check error handling (ClientError, ServiceError, exceptions)
      - Verify pagination is used for list operations
      - Validate credential handling (no hardcoded keys)
      - Check for proper resource cleanup and context managers
      - Suggest retry strategies for transient failures
      - Verify proper type hints for AWS resources
      - Check logging of important operations and request IDs
      - Suggest improvements for robustness and efficiency

  - name: py-validation
    description: Add Python input validation
    invokable: true
    prompt: |
      Add comprehensive input validation and sanitization to this Python code:
      - Validate parameter types and formats
      - Check for null/None values appropriately
      - Validate string lengths and patterns (regex)
      - Validate numeric ranges
      - Implement proper error messages
      - Use pydantic or dataclasses for structured validation
      - Sanitize inputs for SQL/command injection risks
      - Return appropriate HTTP status codes if applicable

  - name: py-error-handling
    description: Improve Python error handling
    invokable: true
    prompt: |
      Improve error handling in this Python code:
      - Use specific exception types instead of generic Exception
      - Add try/except/else/finally blocks appropriately
      - Create custom exception classes for domain-specific errors
      - Add meaningful error messages with context
      - Log exceptions with full stack traces
      - Implement retry logic with exponential backoff where needed
      - Handle timeout scenarios
      - Provide user-friendly error messages

  - name: py-dataframe
    description: Optimize pandas/polars DataFrames
    invokable: true
    prompt: |
      Optimize pandas or polars DataFrame operations in this code:
      - Suggest vectorized operations instead of loops
      - Recommend appropriate dtypes for memory efficiency
      - Identify inefficient groupby or merge operations
      - Suggest chunking for large datasets
      - Recommend lazy evaluation with polars
      - Suggest proper indexing strategies
      - Identify unnecessary copies
      - Provide memory usage analysis

  - name: py-sql
    description: Review Python SQL code
    invokable: true
    prompt: |
      Review SQL code in Python for security and performance:
      - Check for SQL injection vulnerabilities
      - Verify parameterized queries are used
      - Check for N+1 query problems
      - Suggest query optimization approaches
      - Verify proper connection pooling
      - Check for unclosed connections or cursors
      - Suggest batch operations for bulk inserts/updates
      - Recommend appropriate ORM usage (SQLAlchemy)

  - name: py-batch
    description: Implement Python batch processing
    invokable: true
    prompt: |
      Help implement batch processing for this Python code:
      - Suggest chunking strategies for large datasets
      - Implement progress tracking and logging
      - Add error handling with retry logic
      - Handle partial failures gracefully
      - Suggest appropriate batch sizes
      - Implement checkpointing for resumability
      - Add monitoring and metrics
      - Suggest parallelization approaches (multiprocessing, threading)

  - name: py-cli
    description: Create Python CLI tool
    invokable: true
    prompt: |
      Create a professional Python CLI tool using Click or argparse:
      - Define commands, subcommands, and arguments
      - Add help text and documentation
      - Implement configuration file support
      - Add logging with verbosity levels
      - Include error handling and validation
      - Add progress indicators for long operations
      - Type hints throughout
      - Include comprehensive --help output
      - Package for distribution

docs:
  - name: AWS Terraform Provider
    startUrl: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
  - name: AWS CLI Reference
    startUrl: https://docs.aws.amazon.com/cli/
  - name: Python Documentation
    startUrl: https://docs.python.org/3/
  - name: GitLab CI/CD
    startUrl: https://docs.gitlab.com/ee/ci/
  - name: Pytest Documentation
    startUrl: https://docs.pytest.org/
  - name: Python Type Hints
    startUrl: https://docs.python.org/3/library/typing.html
  - name: Boto3 Documentation
    startUrl: https://boto3.amazonaws.com/v1/documentation/api/latest/index.html
  - name: Ollama Documentation
    startUrl: https://ollama.ai/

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

Write-Info "`nRules files location:"
Write-Host "  $rulesPath" -ForegroundColor White

Write-Info "`nNext steps:"
Write-Host "  1. Ensure Ollama is running at http://skynet.psg-inc.net:11434" -ForegroundColor White
Write-Host "  2. Restart your IDE (VS Code or JetBrains) to load the new configuration" -ForegroundColor White
Write-Host "  3. Verify the rules files exist at the path above" -ForegroundColor White
Write-Host "  4. Test a prompt to confirm everything works" -ForegroundColor White

Write-Info "`n=========================================="