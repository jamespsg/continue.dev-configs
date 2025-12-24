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
