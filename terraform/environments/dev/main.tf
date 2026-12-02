terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
provider "aws" {
  region = var.region
}
variable "region" {
  type    = string
  default = "us-east-1"
}
variable "azs" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
  validation {
    condition     = length(var.azs) == 2 && length(distinct(var.azs)) == 2
    error_message = "Specify two distinct availability zones."
  }
}
locals {
  networks = { application = "10.10.0.0/16", shared = "10.20.0.0/16" }
}
module "vpc" {
  for_each = local.networks
  source   = "../../modules/vpc"
  name     = each.key
  cidr     = each.value
  azs      = var.azs
}
module "transit" {
  source = "../../modules/transit-gateway"
  attachments = { for k, v in module.vpc : k => {
    vpc_id     = v.vpc_id
    subnet_ids = v.attachment_subnets
  } }
}
variable "allow_application_shared" {
  type    = bool
  default = false
}
resource "aws_ec2_transit_gateway_route" "cross_segment" {
  for_each                       = var.allow_application_shared ? local.networks : {}
  destination_cidr_block         = each.value
  transit_gateway_attachment_id  = module.transit.attachment_ids[each.key]
  transit_gateway_route_table_id = module.transit.route_table_ids[each.key == "application" ? "shared" : "application"]
}
resource "aws_route" "cross_segment" {
  for_each               = var.allow_application_shared ? local.networks : {}
  route_table_id         = module.vpc[each.key == "application" ? "shared" : "application"].workload_route_table_id
  destination_cidr_block = each.value
  transit_gateway_id     = module.transit.id
  depends_on             = [module.transit]
}
variable "vpn_peers" {
  type = map(object({
    public_ip = string
    asn       = number
  }))
  default = {}
}
module "vpn" {
  for_each           = var.vpn_peers
  source             = "../../modules/site-to-site-vpn"
  transit_gateway_id = module.transit.id
  peer_public_ip     = each.value.public_ip
  peer_asn           = each.value.asn
  name               = each.key
}
resource "aws_ec2_transit_gateway_route_table" "external" {
  transit_gateway_id = module.transit.id
  tags               = { Name = "external-isolated" }
}
resource "aws_ec2_transit_gateway_route_table_association" "external" {
  for_each                       = module.vpn
  transit_gateway_attachment_id  = each.value.attachment_id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.external.id
}
output "transit_gateway_id" { value = module.transit.id }
