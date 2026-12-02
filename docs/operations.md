# Operations runbook

## AWS diagnostics
Run read-only commands using an authorized AWS CLI profile and the correct region:
```sh
aws ec2 describe-vpn-connections --vpn-connection-ids "$VPN_ID"
aws ec2 describe-transit-gateway-attachments --filters "Name=transit-gateway-id,Values=$TGW_ID"
aws ec2 search-transit-gateway-routes --transit-gateway-route-table-id "$RT_ID" --filters Name=state,Values=active,blackhole
```
Inspect tunnel telemetry, accepted routes, route associations and return paths. VPN connection output may include sensitive configuration; do not publish raw output.

## Azure diagnostics
```sh
az network vnet-gateway list-bgp-peer-status -g "$RG" -n "$GATEWAY"
az network vpn-connection list -g "$RG" --query '[].{name:name,status:connectionStatus}'
```
Use Network Watcher connection troubleshoot from an authorized workload. Verify security groups, NSGs, host firewalls and application ports separately.

## Observability
Configure AWS CloudWatch VPN TunnelState and traffic alarms, VPC Flow Logs and TGW Flow Logs where appropriate. Configure Azure VPN Gateway diagnostic settings and alerts. These are recommended controls, not provisioned by the baseline. Define retention and redact sensitive identifiers.

## Incident handling
Check tunnel state, BGP, effective routes, then workload security and application health. Capture timestamps and evidence. Do not change routing until the impact and rollback path are understood.
