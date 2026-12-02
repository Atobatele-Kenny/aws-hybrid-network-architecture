variable "name" { type = string }
variable "cidr" { type = string }
variable "azs" { type = list(string) }
resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = var.name }
}
resource "aws_subnet" "attachment" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.this.id
  availability_zone = var.azs[count.index]
  cidr_block        = cidrsubnet(var.cidr, 8, count.index)
  tags              = { Name = "${var.name}-attachment-${count.index}" }
}
resource "aws_subnet" "workload" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.this.id
  availability_zone = var.azs[count.index]
  cidr_block        = cidrsubnet(var.cidr, 8, count.index + 16)
  tags              = { Name = "${var.name}-workload-${count.index}" }
}
resource "aws_route_table" "workload" {
  vpc_id = aws_vpc.this.id
}
resource "aws_route_table_association" "workload" {
  count          = length(var.azs)
  subnet_id      = aws_subnet.workload[count.index].id
  route_table_id = aws_route_table.workload.id
}
output "vpc_id" { value = aws_vpc.this.id }
output "attachment_subnets" { value = aws_subnet.attachment[*].id }
output "workload_route_table_id" { value = aws_route_table.workload.id }
