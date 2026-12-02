variable "attachments" {
  type = map(object({
    vpc_id     = string
    subnet_ids = list(string)
  }))
}
resource "aws_ec2_transit_gateway" "this" {
  description                     = "Hybrid reference network"
  amazon_side_asn                 = 64512
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  auto_accept_shared_attachments  = "disable"
}
resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each                                        = var.attachments
  transit_gateway_id                              = aws_ec2_transit_gateway.this.id
  vpc_id                                          = each.value.vpc_id
  subnet_ids                                      = each.value.subnet_ids
  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false
}
resource "aws_ec2_transit_gateway_route_table" "segment" {
  for_each           = var.attachments
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  tags               = { Name = each.key }
}
resource "aws_ec2_transit_gateway_route_table_association" "segment" {
  for_each                       = var.attachments
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.segment[each.key].id
}
output "id" { value = aws_ec2_transit_gateway.this.id }
output "attachment_ids" { value = { for k, v in aws_ec2_transit_gateway_vpc_attachment.this : k => v.id } }
output "route_table_ids" { value = { for k, v in aws_ec2_transit_gateway_route_table.segment : k => v.id } }
