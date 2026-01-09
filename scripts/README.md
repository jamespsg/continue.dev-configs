# VSCode Continue Integration

This repository contains configuration and documentation for integrating VSCode Continue with our local Ollama instance.

## Setup Instructions

### Prerequisites
- VSCode installed
- PowerShell (for running setup scripts)
- Access to the local Ollama instance

### Quick Setup

1. **Run the Setup Scripts**
   ```powershell
   # 1. Create Continue configuration with Ollama settings
   .\1-create-continue-config-yaml.ps1
   
   # 2. Create all rules files (terraform.md, powershell.md, python.md, etc.)
   .\2-continue-rules.ps1
   
   # 3. Optional: Disable VSCode Copilot to avoid conflicts
   .\3-disable-vscode-copilot.ps1
   ```

2. **Install Continue Extension**
   - Open VSCode
   - Go to Extensions (Ctrl+Shift+X)
   - Search for "Continue" and install it
   - The extension will automatically use your pre-configured settings
   - **Optional**: Right-click the Continue icon in the left sidebar and select "Move to Right Panel" for better workflow

3. **Verify Setup**
   - Open Continue chat in VSCode
   - Confirm **qwen2.5-tools** is selected as the model
   - Test a slash command like `/py-debug` to verify prompts are loaded

### Manual Copilot Disable (Alternative to Script 3)

If you prefer not to run the PowerShell script, you can manually disable Copilot:
- Open Command Palette (Ctrl+Shift+P)
- Type "Preferences: Open User Settings (JSON)"
- Add: `"github.copilot.enable": { "*": false }`
- Or use Settings UI: search "copilot" and uncheck "Github Copilot: Enable"

### Important Usage Guidelines

⚠️ **GPU Limitations - Chat Mode Only**

Due to current GPU and model constraints:
- **Use CHAT MODE ONLY** - Agent and planning modes are not recommended
- Our current GPU setup has limited capacity
- Available models are optimized for chat interactions
- Agent and planning modes will be available after future GPU and model upgrades

### Best Practices

- Stick to chat-based interactions for optimal performance
- Use qwen2.5-tools as your default model selection
- Avoid complex multi-step agent workflows until hardware upgrade
- Keep conversations focused and concise to maximize response speed

## Usage Guide

### Adding Context to Continue

**Right-click Context Menu:**
- Right-click any file or folder in VSCode Explorer
- Select "Add to Continue Context" to include it in your chat
- Files and folders will be available for Continue to reference

**@ Mentions in Chat:**
- Type `@` in Continue chat to see available context options
- `@current` - References the currently open file
- `@folder` - References entire folders you've added
- `@filename` - References specific files by name

### Workflow Overview

```mermaid
graph TD
    A[Open VSCode] --> B[Activate Continue Chat]
    B --> C{Add Context}
    C --> D[Right-click file/folder: Add to Continue Context]
    C --> E[Highlight code + Ctrl+L]
    C --> F[Use @ mentions in chat]
    D --> G{Select Interaction Type}
    E --> G
    F --> G
    G --> H[Code Questions]
    G --> I[Code Generation]
    G --> J[Code Review]
    G --> K[Slash Commands /tf-module, /py-debug, etc.]
    H --> L[Ask about existing code]
    I --> M[Request new functions/features]
    J --> N[Get feedback on changes]
    K --> O[Use specialized prompts]
    L --> P[Click Apply at top of code boxes]
    M --> P
    N --> P
    O --> P
    P --> Q[Review & Accept Changes]
```

### Common Use Cases & Examples

#### 1. Code Explanation
**Prompt:** "Explain what this function does"
```javascript
// Highlight code in editor, press Ctrl+L to add to chat, then ask Continue
function processUserData(users) {
    return users.filter(u => u.active).map(u => u.name);
}
```

#### 2. Code Generation
**Prompt:** "Create a function that validates email addresses"
- Continue will generate the function
- Click "Apply" at the top of the code box to apply the suggestion directly to your file

#### 3. Code Review & Refactoring
**Prompt:** "How can I improve this code's performance?"
- Highlight problematic code, press Ctrl+L to add to chat
- Continue will suggest optimizations
- Apply changes incrementally

#### 4. Documentation Generation
**Prompt:** "Add JSDoc comments to this function"
- Select function
- Continue adds proper documentation
- Click "Apply" at the top of the code box

### Continue Features & Commands

#### Custom Prompts
Our configuration includes specialized prompts for DevOps and Infrastructure tasks. Type `/` in the chat to access:

**Terraform Prompts:**
- `/tf-module` - Create reusable Terraform modules with proper structure
- `/tf-review` - Review Terraform code for security and best practices
- `/tf-migrate` - Help with Terraform resource migrations and imports
- `/tf-optimize` - Optimize Terraform code for performance and maintainability
- `/tf-test` - Create comprehensive Terraform tests

**PowerShell Prompts:**
- `/ps-function` - Create advanced PowerShell functions with proper structure
- `/ps-review` - Review PowerShell code for PSScriptAnalyzer compliance
- `/ps-ci` - Create GitLab CI/CD pipelines for PowerShell projects

**Python Prompts:**
- `/py-debug` - Debug Python code for bugs and issues
- `/py-trace` - Add comprehensive logging and debugging
- `/py-security` - Security review focusing on OWASP Top 10
- `/py-test` - Generate pytest test cases with fixtures
- `/py-docstring` - Generate Google/NumPy style docstrings
- `/py-lint` - Review code quality and PEP 8 compliance
- `/py-refactor` - Suggest refactoring improvements
- `/py-perf` - Optimize performance and identify bottlenecks
- `/py-async` - Convert synchronous code to async/await
- `/py-boto3-review` - Review boto3 AWS code for best practices

**Cloud Security Prompts:**
- `/aws-secure` - Review AWS resources for security best practices
- `/azure-secure` - Review Azure resources for security compliance
- `/gcp-secure` - Review GCP resources for security standards

**DevOps Prompts:**
- `/gitlab-pipeline` - Create GitLab CI/CD pipelines for Terraform
- `/gitlab-secure` - Secure GitLab pipeline configurations
- `/doc-arch` - Document architecture with diagrams and runbooks
- `/troubleshoot` - Troubleshoot infrastructure issues systematically
- `/cost-optimize` - Analyze and optimize cloud costs

#### Rules Configuration
Our setup includes comprehensive rules files that Continue automatically references:

**terraform.md** - Terraform best practices including:
- Version constraints and state management
- AWS/Azure/GCP specific guidelines
- Resource tagging and naming conventions
- Security and compliance requirements

**powershell.md** - PowerShell standards covering:
- Approved verb usage and naming conventions
- Advanced function syntax with CmdletBinding
- Error handling and security practices
- PSScriptAnalyzer compliance

**python.md** - Python development rules including:
- PEP 8 compliance and type hints
- AWS/Azure/GCP SDK best practices
- Testing with pytest and code coverage
- Security and performance guidelines

**cloud-security.md** - Security standards for:
- Secrets management and access control
- Network security and encryption
- Monitoring and compliance requirements
- Data protection policies

**general.md** - DevOps best practices covering:
- Infrastructure as Code principles
- GitLab CI/CD pipeline standards
- Documentation requirements
- Testing and operational excellence

Continue automatically applies these rules when generating code, ensuring consistency across all projects.

### Configuration Rules & Guidelines

#### Model Selection Rules
- **Primary:** qwen2.5-tools (speed + functionality balance)
- **Fallback:** Use other available models only if primary is unavailable
- **Avoid:** Cloud models (not configured in our setup)

#### Interaction Guidelines
- **DO:** Use specific, focused prompts
- **DO:** Provide context by highlighting relevant code
- **DON'T:** Ask for complex multi-file refactoring
- **DON'T:** Use agent mode or planning features

#### Performance Tips
- Keep conversations under 10 exchanges for optimal speed
- Start new conversations for different topics
- Use the "Apply" button at the top of code boxes instead of copy/paste
- Remember to press Ctrl+L after highlighting code to add it to chat context

### Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+I` | Open Continue chat |
| `Ctrl+Shift+I` | Quick question about selected code |
| `Ctrl+L` | Add highlighted code to chat context |

### Troubleshooting

#### Common Issues

**Slow responses:**
- Switch to qwen2.5-tools if using different model
- Keep prompts concise
- Avoid multiple simultaneous requests

**Apply steps not working:**
- Ensure you're using qwen2.5-tools model
- Try rephrasing request more specifically
- Use the "Apply" button at the top of code boxes instead of manual copy/paste

## Support & Questions

For any questions or assistance with this VSCode Continue integration:

**Contact:** James Emling, Staff DevOps Engineer

**Teams Chat:** Join the SOI channel where the team can help each other with setup, troubleshooting, and best practices.
