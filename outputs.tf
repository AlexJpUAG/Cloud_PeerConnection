output "same_region_peering_id" {
  value = length(aws_vpc_peering_connection.same_region) > 0 ? aws_vpc_peering_connection.same_region[0].id : ""
}

output "diff_region_peering_id" {
  value = length(aws_vpc_peering_connection.diff_region) > 0 ? aws_vpc_peering_connection.diff_region[0].id : ""
}

output "cross_account_peering_id" {
  value = length(aws_vpc_peering_connection.cross_account_requester) > 0 ? aws_vpc_peering_connection.cross_account_requester[0].id : ""
}