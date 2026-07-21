output "subnet_id" {
  value = try(aws_db_subnet_group.vss[0].id, "")
}
output "subnet_arn" {
  value = try(aws_db_subnet_group.vss[0].arn, "")
}
output "subnet_supported_network_types" {
  value = try(aws_db_subnet_group.vss[0].supported_network_types, "")
}
output "params_id" {
  value = try(aws_rds_cluster_parameter_group.vss[0].id, "")
}
output "params_arn" {
  value = try(aws_rds_cluster_parameter_group.vss[0].arn, "")
}
output "rds_arn" {
  value = try(aws_rds_cluster.vss[0].arn, "")
}
output "rds_id" {
  value = try(aws_rds_cluster.vss[0].id, "")
}
output "rds_cluster_identifier" {
  value = try(aws_rds_cluster.vss[0].cluster_identifier, "")
}
output "rds_cluster_resource_id" {
  value = try(aws_rds_cluster.vss[0].cluster_resource_id, "")
}
output "rds_cluster_members" {
  value = try(aws_rds_cluster.vss[0].cluster_members, "")
}
output "rds_availability_zones" {
  value = try(aws_rds_cluster.vss[0].availability_zones, "")
}
output "rds_engine" {
  value = try(aws_rds_cluster.vss[0].engine, "")
}
output "rds_engine_version_actual" {
  value = try(aws_rds_cluster.vss[0].engine_version_actual, "")
}
output "rds_endpoint" {
  value = try(aws_rds_cluster.vss[0].endpoint, "")
}
output "rds_reader_endpoint" {
  value = try(aws_rds_cluster.vss[0].reader_endpoint, "")
}
output "rds_database_name" {
  value = try(aws_rds_cluster.vss[0].database_name, "")
}
output "rds_port" {
  value = try(aws_rds_cluster.vss[0].port, "")
}
output "rds_storage_encrypted" {
  value = try(aws_rds_cluster.vss[0].storage_encrypted, "")
}
output "rds_hosted_zone_id" {
  value = try(aws_rds_cluster.vss[0].hosted_zone_id, "")
}
output "rds_replication_source_identifier" {
  value = try(aws_rds_cluster.vss[0].replication_source_identifier, "")
}