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
