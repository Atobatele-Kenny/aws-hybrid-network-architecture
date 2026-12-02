# ADR 0001: Transit Gateway as the AWS routing hub

Status: Proposed

## Context
Multiple VPCs and external networks require centralized routing with segmentation.

## Decision
Use AWS Transit Gateway with explicit route-table association and propagation. Prefer BGP for supported external peers; document static routing as a fallback.

## Alternatives
VPC peering has lower complexity for a small number of VPCs but is non-transitive. Virtual private gateways suit single-VPC VPN designs. Transit Gateway introduces attachment and processing charges and requires deliberate routing policy.

## Validation
Verify allowed paths, denied paths, asymmetric routing, prefix withdrawal and tunnel failover before production use.
