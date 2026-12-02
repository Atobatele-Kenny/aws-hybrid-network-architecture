# Security

Do not commit credentials, pre-shared keys, Terraform state or real customer network details. Terraform state may contain VPN secrets even when outputs are marked sensitive. Use encrypted, access-controlled remote state for deployments. Report vulnerabilities privately using GitHub private vulnerability reporting if enabled; otherwise avoid posting sensitive details publicly.
