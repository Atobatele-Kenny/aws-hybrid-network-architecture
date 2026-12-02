variable "external_access" {
  description = "Explicitly approved external prefixes and their AWS VPC destination."
  type = map(object({
    peer    = string
    prefix  = string
    segment = string
  }))
  default = {}
  validation {
    condition     = alltrue([for v in values(var.external_access) : can(cidrnetmask(v.prefix)) && contains(["application", "shared"], v.segment) && v.prefix != "0.0.0.0/0"])
    error_message = "Use explicit IPv4 prefixes and known segments; default routes are prohibited."
  }
}
locals {
  external_return_segments = toset([for v in values(var.external_access) : v.segment])
}
resource "aws_ec2_transit_gateway_route" "external_outbound" {
  for_each                       = var.external_access
  destination_cidr_block         = each.value.prefix
  transit_gateway_attachment_id  = module.vpn[each.value.peer].attachment_id
  transit_gateway_route_table_id = module.transit.route_table_ids[each.value.segment]
}
resource "aws_route" "external_outbound" {
  for_each               = var.external_access
  route_table_id         = module.vpc[each.value.segment].workload_route_table_id
  destination_cidr_block = each.value.prefix
  transit_gateway_id     = module.transit.id
  depends_on             = [module.transit]
}
resource "aws_ec2_transit_gateway_route" "external_return" {
  for_each                       = local.external_return_segments
  destination_cidr_block         = local.networks[each.key]
  transit_gateway_attachment_id  = module.transit.attachment_ids[each.key]
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.external.id
}
