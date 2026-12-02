# AWS Hybrid & Multi-Cloud Network Architecture

An independent engineering reference project for secure, resilient connectivity between AWS VPCs, Microsoft Azure and on-premises networks.

## Status

Design and implementation in progress. No cloud resources have been deployed. No connectivity or failover claims have been validated.

## Design objectives

- Centralized AWS Transit Gateway routing with explicit segmentation.
- Redundant IPsec VPN tunnels and dynamic BGP routing.
- Non-overlapping address spaces and least-privilege network access.
- Modular Terraform, automated static checks and operational runbooks.

## Scope

The AWS network is the initial implementation target. Azure and on-premises peer configuration, interoperability and failover require separate validation. GCP and OCI are potential extensions, not implemented integrations.

## Safety

Use isolated test accounts and synthetic network identifiers. Never commit VPN secrets or Terraform state. Review costs before deployment. This project does not automatically deploy resources.
