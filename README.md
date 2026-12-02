# AWS Hybrid & Multi-Cloud Network Architecture

I developed this reference architecture to explore how independent cloud networks can be connected without sacrificing routing control or introducing unnecessary trust between environments.

My starting point is the routing problem itself: which networks need to communicate, how traffic returns, and what happens when a path fails. I chose Transit Gateway as the AWS routing hub because it allows routing policy to be separated from individual VPCs. The Azure gateway is provisioned independently to avoid circular dependencies between the two environments.

Engineering from first principles.

## Architecture

```mermaid
flowchart TD
 A[Application VPC] --> T[AWS Transit Gateway]
 S[Shared services VPC] --> T
 T --- V[AWS IPsec VPN connections]
 V -. Peer integration required .- Z[Azure active-active VPN gateway]
 V -. Peer integration required .- O[On-premises gateway]
 Z --- N[Azure VNet]
```

Dashed links represent integration targets, not verified connectivity.

## Implementation

I have kept the default topology isolated and made cross-network access an explicit configuration decision. The baseline comprises:

- Two AWS VPCs with dedicated attachment and workload subnets across two availability zones.
- Transit Gateway with explicit route associations and opt-in inter-VPC routes.
- Optional AWS-side IKEv2 VPN connections with BGP enabled.
- Separate Azure gateway infrastructure root.
- Explicit static external routing; shared external trust boundary.

## Documentation

- [Addressing](docs/addressing.md)
- [Architecture decision](architecture/decisions/0001-transit-gateway.md)
- [Implementation boundaries](docs/implementation.md)
- [Hybrid integration](docs/hybrid-connectivity.md)
- [Operations](docs/operations.md)
- [Cost model](docs/finops.md)
- [Validation plan](docs/validation-plan.md)
- [Security](SECURITY.md)

## Validation

From the repository root:

```sh
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
terraform -chdir=terraform/environments/azure init -backend=false
terraform -chdir=terraform/environments/azure validate
python3 -m unittest discover -s tests -v
```

[CI results](https://github.com/Atobatele-Kenny/aws-hybrid-network-architecture/actions)

## Limitations

No resources have been deployed. Static validation does not demonstrate operational connectivity. Azure peer connections require manual configuration; dynamic TGW propagation, cross-attachment failover and per-peer isolation are not implemented. Workload firewall controls and monitoring deployment are outside the baseline. Do not apply without reviewing cost, security and routing. This is not a production-ready deployment.
