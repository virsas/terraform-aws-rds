resource "aws_db_subnet_group" "vss" {
  count  = var.subnet_create ? 1 : 0

  name = var.subnet_name
  subnet_ids = var.subnet_subnets

  tags = {
    Name = var.subnet_name
  }
}

resource "aws_rds_cluster_parameter_group" "vss" {
  count  = var.params_create ? 1 : 0

  name   = var.params_name
  family = var.params_family

  dynamic "parameter" {
    for_each = var.params_parameters != null ? var.params_parameters : {}

    content {
      name         = parameter.value.name
      value        = parameter.value.value != null ? parameter.value.value : ""
      apply_method = lookup(parameter.value, "apply_method", "pending-reboot")
    }
  }
}

resource "aws_rds_cluster" "vss" {
  count  = var.rds_create ? 1 : 0

  cluster_identifier                  = var.rds_identifier

  engine                              = var.rds_engine
  engine_mode                         = var.rds_engine_mode
  engine_version                      = var.rds_engine_version

  storage_encrypted                   = var.rds_encrypted
  kms_key_id                          = var.rds_kms_id

  database_name                       = var.rds_database
  master_username                     = var.rds_user
  master_password                     = var.rds_pass
  port                                = var.rds_port

  vpc_security_group_ids              = var.rds_sec_groups
  db_subnet_group_name                = var.rds_subnet_id
  db_cluster_parameter_group_name     = var.rds_parameters_id

  final_snapshot_identifier           = var.rds_final_snapshot_identifier
  skip_final_snapshot                 = var.rds_skip_final_snapshot
  deletion_protection                 = var.rds_deletion_protection

  backup_retention_period             = var.rds_backup_period
  preferred_backup_window             = var.rds_backup_window
  preferred_maintenance_window        = var.rds_maintenance_window

  snapshot_identifier                 = var.rds_snapshot_identifier
  apply_immediately                   = var.rds_apply_immediately
  allow_major_version_upgrade         = var.rds_major_upgrade

  iam_database_authentication_enabled = var.rds_iam_database_authentication_enabled
  copy_tags_to_snapshot               = var.rds_copy_tags_to_snapshot
  iam_roles                           = var.rds_iam_roles
  enabled_cloudwatch_logs_exports     = var.rds_cw_logs

}

resource "aws_rds_cluster_instance" "vss" {
  count = var.rds_create && var.rds_count > 0 ? var.rds_count : 0

  identifier                    = "${var.rds_identifier}-${count.index}"
  cluster_identifier            = aws_rds_cluster.vss[0].id
  promotion_tier                = count.index + 1

  engine                        = var.rds_engine
  engine_version                = var.rds_engine_version
  instance_class                = var.rds_instance

  db_subnet_group_name          = var.rds_subnet_id

  publicly_accessible           = var.rds_public

  auto_minor_version_upgrade    = var.rds_maintenance
  apply_immediately             = var.rds_apply_immediately
  preferred_maintenance_window  = var.rds_maintenance_window
}