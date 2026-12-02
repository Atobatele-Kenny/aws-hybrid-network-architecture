# Cost model

Estimate monthly cost before apply. No live pricing is asserted.

AWS monthly cost = TGW attachment-hours × regional rate + TGW processed GB × rate + VPN connection-hours × rate + applicable data transfer + logging.

Azure monthly cost = gateway-hours × SKU rate + public IP-hours × rate + applicable outbound data transfer + monitoring ingestion and retention.

Use 730 hours as an average month for continuous operation. Model two VPC attachments and two VPN connections for an active-active Azure peer design; add on-premises VPN connections separately. Verify whether VPN-related TGW attachment charges apply using current AWS pricing. Avoid double-counting traffic. Use actual regional pricing and traffic direction. A gateway can incur charges even when idle.

Official calculators: https://calculator.aws/ and https://azure.microsoft.com/pricing/calculator/.
