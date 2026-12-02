variable "transit_gateway_id" { type = string }
variable "peer_public_ip" { type = string }
variable "peer_asn" { type = number }
variable "name" { type = string }
resource "aws_customer_gateway" "peer" {
  bgp_asn    = var.peer_asn
  ip_address = var.peer_public_ip
  type       = "ipsec.1"
  tags       = { Name = var.name }
}
resource "aws_vpn_connection" "peer" {
  customer_gateway_id  = aws_customer_gateway.peer.id
  transit_gateway_id   = var.transit_gateway_id
  type                 = "ipsec.1"
  static_routes_only   = false
  tunnel1_ike_versions = ["ikev2"]
  tunnel2_ike_versions = ["ikev2"]
  tags                 = { Name = var.name }
}
output "attachment_id" { value = aws_vpn_connection.peer.transit_gateway_attachment_id }
output "vpn_id" { value = aws_vpn_connection.peer.id }
