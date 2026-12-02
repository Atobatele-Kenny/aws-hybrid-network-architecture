# Addressing and routing design

| Network | CIDR | ASN |
|---|---|---|
| AWS application VPC | 10.10.0.0/16 | — |
| AWS shared services VPC | 10.20.0.0/16 | — |
| Azure VNet | 10.30.0.0/16 | 65515 |
| On-premises | 10.40.0.0/16 | 65040 |
| AWS Transit Gateway | — | 64512 |

These are illustrative allocations, not production assignments. Validate overlap against all connected networks before deployment. Reserve distinct attachment subnets in two availability zones per VPC. Use explicit route-table associations and propagation; do not enable default propagation. Application and shared-services connectivity must be explicitly authorized. BGP advertisements and return paths must be validated at each peer. Redundant tunnels alone do not establish end-to-end high availability.
