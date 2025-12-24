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
