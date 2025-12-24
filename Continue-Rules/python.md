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
