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
