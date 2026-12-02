# Security considerations

I designed the routing baseline around explicit network access rather than automatic route propagation. VPC attachments are isolated by default, and cross-network routes must be deliberately configured. The external VPN attachments currently share a trust boundary; this is a limitation, not a substitute for per-peer isolation or workload firewall controls.

I have kept credentials, pre-shared keys and real customer network configurations out of the implementation. Terraform state can still contain VPN secrets even when outputs are marked sensitive. For an operational deployment, I recommend encrypted remote state with restricted access, controlled secret management and monitoring of VPN and routing activity.

Before production adoption, validate route permissions, peer trust, workload security and recovery behaviour independently.

## Reporting vulnerabilities

Use GitHub private vulnerability reporting where enabled. Do not post credentials, state files or sensitive network details in public issues or pull requests.
