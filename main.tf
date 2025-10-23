data "aws_caller_identity" "current" {}
data "aws_caller_identity" "account_b" {
  provider = aws.account_b
}

data "aws_route_tables" "default" {}

module "same_region_vpc_a" {
  source     = "./modules/vpc"
  cidr_block = var.vpcs.vpc_a.cidr_block
  name       = "${var.vpcs.vpc_a.name}-same-region"
}

module "same_region_vpc_b" {
  source     = "./modules/vpc"
  cidr_block = var.vpcs.vpc_b.cidr_block
  name       = "${var.vpcs.vpc_b.name}-same-region"
}

resource "aws_vpc_peering_connection" "same_region" {
  count = var.create_same_region ? 1 : 0

  vpc_id        = module.same_region_vpc_a.vpc_id
  peer_vpc_id   = module.same_region_vpc_b.vpc_id
  peer_region   = var.default_region
  peer_owner_id = data.aws_caller_identity.current.account_id

  tags = { Name = "peering-same-region" }
}

module "diff_region_vpc_a" {
  source     = "./modules/vpc"
  cidr_block = var.vpcs.vpc_a.cidr_block
  name       = "${var.vpcs.vpc_a.name}-region-a"
}

module "diff_region_vpc_b" {
  source     = "./modules/vpc"
  providers  = { aws = aws.region_b }
  cidr_block = var.vpcs.vpc_b.cidr_block
  name       = "${var.vpcs.vpc_b.name}-region-b"
}

resource "aws_vpc_peering_connection" "diff_region" {
  count = var.create_diff_region ? 1 : 0

  vpc_id        = module.diff_region_vpc_a.vpc_id
  peer_vpc_id   = module.diff_region_vpc_b.vpc_id
  peer_region   = var.region_b
  peer_owner_id = data.aws_caller_identity.current.account_id

  tags = { Name = "peering-diff-region" }
}

module "cross_account_vpc_a" {
  source     = "./modules/vpc"
  cidr_block = var.vpcs.vpc_a.cidr_block
  name       = "${var.vpcs.vpc_a.name}-acc-a"
}

module "cross_account_vpc_b" {
  source     = "./modules/vpc"
  providers  = { aws = aws.account_b }
  cidr_block = var.vpcs.vpc_b.cidr_block
  name       = "${var.vpcs.vpc_b.name}-acc-b"
}

resource "aws_vpc_peering_connection" "cross_account_requester" {
  count = var.create_cross_account ? 1 : 0

  vpc_id        = module.cross_account_vpc_a.vpc_id
  peer_vpc_id   = module.cross_account_vpc_b.vpc_id
  peer_region   = var.account_b_region
  peer_owner_id = data.aws_caller_identity.account_b.account_id

  tags = { Name = "peering-cross-account" }
}

resource "aws_vpc_peering_connection_accepter" "cross_account_accepter" {
  count = var.create_cross_account ? 1 : 0
  provider = aws.account_b
  vpc_peering_connection_id = aws_vpc_peering_connection.cross_account_requester[0].id
  auto_accept = true
}

resource "aws_route" "same_region_to_b" {
  count = var.create_same_region ? 1 : 0
  route_table_id = data.aws_route_tables.default.ids[0]
  destination_cidr_block = module.same_region_vpc_b.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.same_region[0].id
}