# Hybrid connectivity integration

The Azure root provisions an active-active route-based gateway with two public IPs and BGP ASN 65515. It is separate from the AWS root to avoid circular provisioning dependencies.

1. Provision the Azure gateway only after cost and plan approval.
2. Use its two public IPs as separate AWS customer gateways (ASN 65515).
3. Retrieve the AWS tunnel outside addresses, inside BGP addresses and negotiated configuration securely.
4. Configure Azure local network gateways and IPsec connections for the AWS tunnel endpoints, including compatible APIPA BGP addresses and matching cryptographic policy. This peer configuration is a manual integration step, not implemented by Terraform here.
5. Validate BGP sessions and traffic on each path. Do not assume all four AWS tunnels are operational.

The AWS external_access configuration uses explicit static TGW routes toward VPN attachments; BGP is enabled at the VPN layer but dynamic TGW propagation is not enabled. Static routes do not provide automatic failover between distinct VPN attachments. The shared external route table permits all attached external peers to route toward any enabled return segment; use only mutually trusted peers in this baseline. Per-peer route tables, route filtering and workload security controls are required before using mutually untrusted peers. Routing is not a firewall.

No live tests have been performed.
